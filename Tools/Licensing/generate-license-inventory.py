#!/usr/bin/env python3
"""Generate exact NuGet and npm dependency inventories for release notices."""

from __future__ import annotations

import argparse
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import tempfile
import xml.etree.ElementTree as ET

def safe_package_name(name: str) -> str:
    return (
        name.replace("@", "at_")
        .replace("/", "__")
        .replace("\\", "__")
        .replace("%", "_")
    )


def run_json(command: list[str], cwd: Path) -> dict:
    result = subprocess.run(
        command,
        cwd=cwd,
        check=True,
        text=True,
        capture_output=True,
    )
    return json.loads(result.stdout)


def package_pairs(tree: dict) -> set[tuple[str, str]]:
    packages: set[tuple[str, str]] = set()

    def visit(node: dict) -> None:
        for name, dependency in node.get("dependencies", {}).items():
            version = dependency.get("version")
            if version:
                packages.add((name, version))
            visit(dependency)

    visit(tree)
    return packages


def npm_licenses(node_modules: Path) -> dict[tuple[str, str], str]:
    licenses: dict[tuple[str, str], str] = {}
    if not node_modules.exists():
        return licenses

    for package_json in node_modules.rglob("package.json"):
        try:
            package = json.loads(package_json.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError, json.JSONDecodeError):
            continue
        name = package.get("name")
        version = package.get("version")
        license_name = package.get("license", "See package license")
        if isinstance(license_name, dict):
            license_name = license_name.get("type", "See package license")
        if name and version:
            licenses[(name, str(version))] = str(license_name)
    return licenses


def copy_runtime_notices(
    staging_directory: Path | None, electron_directory: Path
) -> None:
    if not staging_directory:
        return

    electron_dist = electron_directory / "node_modules/electron/dist"
    for source in (electron_dist / "LICENSE", electron_dist / "LICENSES.chromium.html"):
        if not source.exists():
            continue
        target = staging_directory / "electron" / source.name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)

    dotnet_root = Path(os.environ.get("DOTNET_ROOT", "")).expanduser()
    if not dotnet_root.exists():
        dotnet_path = shutil.which("dotnet")
        dotnet_root = Path(dotnet_path).resolve().parent if dotnet_path else Path()
    for source_name in ("LICENSE.txt", "ThirdPartyNotices.txt"):
        source = dotnet_root / source_name
        if not source.exists():
            continue
        target = staging_directory / "dotnet" / source_name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)


def reset_staging_directory(path: Path, protected_directories: set[Path]) -> None:
    if path in protected_directories or path == path.parent:
        raise ValueError(f"refusing to replace protected directory: {path}")
    if path.exists():
        shutil.rmtree(path)
    path.mkdir(parents=True)


def copy_selected_package_licenses(
    audit_directory: Path,
    application_directory: Path,
    package_kind: str,
    selected_packages: set[tuple[str, str]],
) -> None:
    for name, version in selected_packages:
        source = (
            audit_directory
            / package_kind
            / safe_package_name(name)
            / version
        )
        if not source.exists():
            continue
        target = (
            application_directory
            / package_kind
            / safe_package_name(name)
            / version
        )
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copytree(source, target, dirs_exist_ok=True)


def application_reference_overrides(
    rows: list[tuple[str, str, str, str]]
) -> list[tuple[str, str, str, str]]:
    overrides = {
        ("QuestPDF", "2026.9.2"): (
            "Package file: LICENSE.md [questpdf/QuestPDF-PackageLicense.txt]"
        ),
        ("SQLite", "3.53.4"): (
            "Package file: LICENSE.txt [SQLite-LICENSE.txt]"
        ),
    }
    return [
        (name, version, scope, overrides.get((name, version), license_text))
        for name, version, scope, license_text in rows
    ]

def npm_inventory(
    tree: dict,
    production_tree: dict | None,
    node_modules: Path,
    scope: str,
    staging_directory: Path | None,
    notice_license_prefix: str,
) -> list[tuple[str, str, str, str]]:
    all_packages = package_pairs(tree)
    production_packages = package_pairs(production_tree) if production_tree else set()
    licenses = npm_licenses(node_modules)
    rows = []
    staged_by_package = {}
    if staging_directory:
        for package_json in node_modules.rglob("package.json"):
            try:
                package = json.loads(package_json.read_text(encoding="utf-8"))
            except (OSError, UnicodeDecodeError, json.JSONDecodeError):
                continue
            name = package.get("name")
            version = str(package.get("version"))
            if not name or not version:
                continue
            candidates = sorted(
                path
                for path in package_json.parent.iterdir()
                if path.is_file()
                and (
                    path.name.lower().startswith("license")
                    or path.name.lower().startswith("notice")
                )
            )
            for source in candidates:
                target = (
                    staging_directory
                    / "npm"
                    / safe_package_name(name)
                    / version
                    / source.name
                )
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(source, target)
                staged_by_package[(name, version)] = (
                    f"{notice_license_prefix}/"
                    if notice_license_prefix
                    else ""
                ) + str(target.relative_to(staging_directory))
                break

    for name, version in all_packages:
        package_scope = scope
        if production_tree:
            package_scope = (
                "Desktop runtime"
                if name == "electron"
                else "Runtime"
                if (name, version) in production_packages
                else "Build/tooling"
            )
        staged_license = staged_by_package.get((name, version), "")
        suffix = f" [{staged_license}]" if staged_license else ""
        rows.append(
            (
                name,
                version,
                package_scope,
                licenses.get((name, version), "See package license") + suffix,
            )
        )
    return sorted(rows, key=lambda row: (row[2], row[0].lower(), row[1]))


def nuget_inventory(
    assets_path: Path,
    package_cache: Path,
    staging_directory: Path | None,
    notice_license_prefix: str,
) -> list[tuple[str, str, str, str]]:
    assets = json.loads(assets_path.read_text(encoding="utf-8"))
    direct_packages = {
        dependency.split(" ", 1)[0].lower()
        for dependencies in assets.get("projectFileDependencyGroups", {}).values()
        for dependency in dependencies
    }
    rows = []
    for key, library in assets.get("libraries", {}).items():
        if library.get("type") != "package":
            continue
        name, version = key.rsplit("/", 1)
        package_directory = package_cache / name.lower() / version
        nuspec = next(package_directory.glob("*.nuspec"), None)
        license_name = "See package license"
        staged_license = ""
        if nuspec:
            try:
                root = ET.parse(nuspec).getroot()
                license_element = next(
                    (
                        element
                        for element in root.iter()
                        if element.tag.endswith("license")
                    ),
                    None,
                )
                if license_element is not None:
                    license_type = license_element.attrib.get("type")
                    license_value = (license_element.text or "").strip()
                    license_name = (
                        license_value
                        if license_type == "expression"
                        else f"Package file: {license_value}"
                    )
                    if staging_directory and license_type == "file":
                        source = package_directory / license_value
                        if source.exists():
                            target = (
                                staging_directory
                                / "nuget"
                                / safe_package_name(name)
                                / version
                                / source.name
                            )
                            target.parent.mkdir(parents=True, exist_ok=True)
                            shutil.copy2(source, target)
                            staged_license = (
                                f"{notice_license_prefix}/"
                                if notice_license_prefix
                                else ""
                            ) + str(target.relative_to(staging_directory))
            except (OSError, ET.ParseError):
                pass
        relationship = "Direct" if name.lower() in direct_packages else "Transitive"
        suffix = f" [{staged_license}]" if staged_license else ""
        rows.append((name, version, relationship, license_name + suffix))
    return sorted(rows, key=lambda row: row[0].lower())


def runtime_nuget_packages(assets_path: Path) -> set[tuple[str, str]]:
    assets = json.loads(assets_path.read_text(encoding="utf-8"))
    excluded_roots = {
        "microsoft.entityframeworkcore.design",
        "microsoft.entityframeworkcore.tools",
    }
    targets = assets.get("targets", {})
    target_name = next(
        (
            name
            for name in targets
            if name.lower().startswith(".net11.0/linux-x64")
            or name.lower().startswith("net11.0/linux-x64")
        ),
        next(
            (
                name
                for name in targets
                if "linux-x64" in name.lower()
            ),
            next(iter(targets), ""),
        ),
    )
    libraries = targets.get(target_name, {})
    direct = {
        dependency.split(" ", 1)[0].lower()
        for dependencies in assets.get("projectFileDependencyGroups", {}).values()
        for dependency in dependencies
        if dependency.split(" ", 1)[0].lower() not in excluded_roots
    }
    packages_by_name: dict[str, list[tuple[str, str, dict]]] = {}
    for key, package in libraries.items():
        if package.get("type") == "project":
            continue
        name, version = key.rsplit("/", 1)
        packages_by_name.setdefault(name.lower(), []).append((name, version, package))

    pending = list(direct)
    selected: set[tuple[str, str]] = set()
    while pending:
        name = pending.pop().lower()
        for package_name, version, package in packages_by_name.get(name, []):
            identity = (package_name, version)
            if identity in selected:
                continue
            selected.add(identity)
            pending.extend(package.get("dependencies", {}))
    return selected


def markdown_table(
    heading: str,
    rows: list[tuple[str, str, str, str]],
    scope_heading: str,
) -> list[str]:
    lines = [
        f"### {heading}",
        "",
        f"| Package | Version | {scope_heading} | License |",
        "| --- | --- | --- | --- |",
    ]
    lines.extend(f"| {row[0]} | {row[1]} | {row[2]} | {row[3]} |" for row in rows)
    return lines


def plain_text_section(
    heading: str, rows: list[tuple[str, str, str, str]]
) -> list[str]:
    lines = [heading, "=" * len(heading), ""]
    lines.extend(f"{row[0]}@{row[1]} | {row[2]} | {row[3]}" for row in rows)
    lines.append("")
    return lines


def replace_generated_block(
    path: Path, content: str, start_marker: str, end_marker: str
) -> None:
    text = path.read_text(encoding="utf-8")
    if start_marker not in text or end_marker not in text:
        raise ValueError(
            f"{path} does not contain both generated inventory markers"
        )
    start = text.index(start_marker)
    end = text.index(end_marker, start) + len(end_marker)
    path.write_text(text[:start] + content.strip() + text[end:], encoding="utf-8")


def application_license_references(
    rows: list[tuple[str, str, str, str]],
    selected_packages: set[tuple[str, str]],
    package_kind: str,
) -> list[tuple[str, str, str, str]]:
    audit_prefix = f"[Tools/Licensing/Auditing/{package_kind}/"
    application_prefix = f"[{package_kind}/"
    result = []
    for name, version, scope, license_text in rows:
        if (name, version) in selected_packages:
            license_text = license_text.replace(audit_prefix, application_prefix)
        result.append((name, version, scope, license_text))
    return result


def generate() -> None:
    parser = argparse.ArgumentParser(
        description="Generate resolved dependency inventories and license files for Nine.",
        epilog=(
            "Default workflow:\n"
            "  python Tools/Licensing/generate-license-inventory.py \\\n"
            "    --markdown-output /tmp/nine-license-inventory.md \\\n"
            "    --text-output /tmp/nine-license-inventory.txt\n\n"
            "The default command also refreshes the complete audit at "
            "Tools/Licensing/Auditing and the shipped runtime subset at "
            "4-Nine/wwwroot/licenses/resolved.\n\n"
            "Refresh the checked-in notice inventories while preserving their\n"
            "hand-written sections:\n"
            "  python Tools/Licensing/generate-license-inventory.py --update-notices"
        ),
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--workspace",
        type=Path,
        default=Path(__file__).resolve().parents[2],
    )
    parser.add_argument("--assets-path", type=Path)
    parser.add_argument("--electron-directory", type=Path)
    parser.add_argument("--electron-builder-version")
    parser.add_argument(
        "--audit-staging-directory",
        type=Path,
        default=None,
        help="Complete direct/transitive package license audit directory.",
    )
    parser.add_argument(
        "--application-staging-directory",
        type=Path,
        default=None,
        help="Runtime license directory included with the application.",
    )
    parser.add_argument(
        "--license-staging-directory",
        type=Path,
        help=(
            "Compatibility alias for --audit-staging-directory. Prefer the "
            "default audit directory for standard release runs."
        ),
    )
    parser.add_argument("--markdown-output", type=Path)
    parser.add_argument("--text-output", type=Path)
    parser.add_argument(
        "--update-notices",
        action="store_true",
        help=(
            "Replace only the generated inventory blocks in "
            "Documentation/Third-Party-Licensing-Notices.md and "
            "4-Nine/wwwroot/licenses/THIRD-PARTY-NOTICES.txt."
        ),
    )
    arguments = parser.parse_args()

    workspace = arguments.workspace.resolve()
    assets_path = (
        arguments.assets_path.resolve()
        if arguments.assets_path
        else workspace / "4-Nine/obj/project.assets.json"
    )
    project_file = workspace / "4-Nine/Nine.csproj"
    project_text = project_file.read_text(encoding="utf-8")
    target_framework_match = re.search(
        r"<TargetFramework>([^<]+)</TargetFramework>", project_text
    )
    if not target_framework_match:
        parser.error("could not determine TargetFramework")
    target_framework = target_framework_match.group(1)
    electron_directory = (
        arguments.electron_directory.resolve()
        if arguments.electron_directory
        else next(
            iter(
                sorted(
                    (
                        path
                        for path in (workspace / "4-Nine/bin").rglob(".electron")
                        if target_framework in path.parts
                    ),
                    key=lambda path: path.stat().st_mtime,
                    reverse=True,
                )
            ),
            None,
        )
    )
    builder_version = arguments.electron_builder_version
    if not builder_version:
        match = re.search(
            r"<ElectronBuilderVersion>([^<]+)</ElectronBuilderVersion>",
            project_text,
        )
        if not match:
            parser.error("could not determine ElectronBuilderVersion")
        builder_version = match.group(1)
    if not assets_path.exists():
        parser.error(f"missing restored assets file: {assets_path}")
    if electron_directory is None or not electron_directory.exists():
        parser.error(f"missing generated Electron directory: {electron_directory}")
    audit_directory = (
        arguments.audit_staging_directory.resolve()
        if arguments.audit_staging_directory
        else (
            arguments.license_staging_directory.resolve()
            if arguments.license_staging_directory
            else workspace / "Tools/Licensing/Auditing"
        )
    )
    application_directory = (
        arguments.application_staging_directory.resolve()
        if arguments.application_staging_directory
        else workspace / "4-Nine/wwwroot/licenses"
    )
    protected_directories = {Path("/"), Path.home(), workspace}
    try:
        reset_staging_directory(audit_directory, protected_directories)
    except ValueError as error:
        parser.error(str(error))
    for generated_subdirectory in (
        application_directory / "npm",
        application_directory / "nuget",
        application_directory / "electron",
    ):
        if generated_subdirectory.exists():
            shutil.rmtree(generated_subdirectory)
    obsolete_canonical = (
        application_directory / "dotnet/THIRD-PARTY-NOTICES.txt",
    )
    for obsolete_file in obsolete_canonical:
        if obsolete_file.exists():
            obsolete_file.unlink()

    electron_tree = run_json(
        ["npm", "ls", "--all", "--json"], electron_directory
    )
    electron_production_tree = run_json(
        ["npm", "ls", "--omit=dev", "--all", "--json"], electron_directory
    )
    electron_rows = npm_inventory(
        electron_tree,
        electron_production_tree,
        electron_directory / "node_modules",
        "Runtime",
        audit_directory,
        "Tools/Licensing/Auditing",
    )

    with tempfile.TemporaryDirectory(prefix="nine-electron-builder-") as temporary:
        builder_directory = Path(temporary)
        (builder_directory / "package.json").write_text(
            '{"private":true}\n', encoding="utf-8"
        )
        subprocess.run(
            [
                "npm",
                "install",
                "--ignore-scripts",
                "--no-audit",
                "--no-fund",
                "--save-dev",
                f"electron-builder@{builder_version}",
            ],
            cwd=builder_directory,
            check=True,
        )
        builder_tree = run_json(["npm", "ls", "--all", "--json"], builder_directory)
        builder_rows = npm_inventory(
            builder_tree,
            None,
            builder_directory / "node_modules",
            "Packaging tooling",
            audit_directory,
            "Tools/Licensing/Auditing",
        )

    copy_runtime_notices(
        audit_directory,
        electron_directory,
    )
    nuget_rows = nuget_inventory(
        assets_path,
        Path.home() / ".nuget/packages",
        audit_directory,
        "Tools/Licensing/Auditing",
    )

    electron_runtime = {
        (row[0], row[1])
        for row in electron_rows
        if row[2] in {"Runtime", "Desktop runtime"}
        and row[0] != "electron"
    }
    nuget_runtime = runtime_nuget_packages(assets_path) - {
        ("QuestPDF", "2026.9.2"),
        ("SQLite", "3.53.4"),
    }
    copy_selected_package_licenses(
        audit_directory, application_directory, "npm", electron_runtime
    )
    copy_selected_package_licenses(
        audit_directory, application_directory, "nuget", nuget_runtime
    )
    copy_runtime_notices(application_directory, electron_directory)

    electron_rows = application_license_references(
        electron_rows, electron_runtime, "npm"
    )
    nuget_rows = application_license_references(
        nuget_rows, nuget_runtime, "nuget"
    )
    nuget_rows = application_reference_overrides(nuget_rows)
    application_manifest = application_directory / "manifest.txt"
    application_manifest.write_text(
        "\n".join(
            [
                "Runtime package licenses/notices shipped with Nine.",
                "",
                "Packages with copied runtime license material:",
            ]
            + [
                f"{row[0]}@{row[1]}"
                for row in electron_rows
                if "[npm/" in row[3]
            ]
            + [
                f"{row[0]}@{row[1]}"
                for row in nuget_rows
                if "[nuget/" in row[3]
            ]
            + [
                "",
                "Component licenses: SQLite-LICENSE.txt, questpdf/",
                "Runtime notices: dotnet/, electron/",
            ]
        )
        + "\n",
        encoding="utf-8",
    )
    generated_at = subprocess.run(
        ["date", "-u", "+%Y-%m-%dT%H:%M:%SZ"],
        check=True,
        text=True,
        capture_output=True,
    ).stdout.strip()

    markdown = [
        "<!-- BEGIN GENERATED DEPENDENCY INVENTORY -->",
        "",
        f"Generated: {generated_at}",
        "",
    ]
    markdown += markdown_table(
        "Resolved NuGet packages", nuget_rows, "Relationship"
    )
    markdown.append("")
    markdown += markdown_table(
        "Resolved Electron host npm packages", electron_rows, "Scope"
    )
    markdown.append("")
    markdown += markdown_table(
        "Resolved electron-builder npm packages", builder_rows, "Scope"
    )
    markdown.extend(["", "<!-- END GENERATED DEPENDENCY INVENTORY -->", ""])

    text = [
        "BEGIN GENERATED DEPENDENCY INVENTORY",
        f"Generated: {generated_at}",
        "",
    ]
    text += plain_text_section("RESOLVED NUGET PACKAGES", nuget_rows)
    text += plain_text_section("RESOLVED ELECTRON HOST NPM PACKAGES", electron_rows)
    text += plain_text_section(
        "RESOLVED ELECTRON-BUILDER NPM PACKAGES", builder_rows
    )
    text.append("END GENERATED DEPENDENCY INVENTORY")

    markdown_text = "\n".join(markdown).rstrip() + "\n"
    plain_text = "\n".join(text).rstrip() + "\n"
    if arguments.markdown_output:
        arguments.markdown_output.write_text(markdown_text, encoding="utf-8")
    else:
        print(markdown_text, end="")
    if arguments.text_output:
        arguments.text_output.write_text(plain_text, encoding="utf-8")
    if arguments.update_notices:
        replace_generated_block(
            workspace
            / "Documentation/Third-Party-Licensing-Notices.md",
            markdown_text,
            "<!-- BEGIN GENERATED DEPENDENCY INVENTORY -->",
            "<!-- END GENERATED DEPENDENCY INVENTORY -->",
        )
        replace_generated_block(
            workspace
            / "4-Nine/wwwroot/licenses/THIRD-PARTY-NOTICES.txt",
            plain_text,
            "BEGIN GENERATED DEPENDENCY INVENTORY",
            "END GENERATED DEPENDENCY INVENTORY",
        )
    if audit_directory:
        missing = [
            row
            for row in nuget_rows + electron_rows + builder_rows
            if "[" not in row[3]
        ]
        manifest = audit_directory / "manifest.txt"
        manifest.write_text(
            "\n".join(
                [
                    "Copied package licenses/notices and metadata-only entries.",
                    "",
                    "Packages without a copied license/notice file:",
                ]
                + [f"{row[0]}@{row[1]} | {row[3]}" for row in missing]
            )
            + "\n",
            encoding="utf-8",
        )


if __name__ == "__main__":
    generate()
