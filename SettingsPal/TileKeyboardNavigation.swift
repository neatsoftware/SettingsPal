//
//  TileKeyboardNavigation.swift
//  Settings Pal
//

import AppKit

/// The tile grid as laid out in the window
enum TileGrid {
    static let columns = 8

    /// Rows with the column of their first tile. The user row sits at the right edge.
    static let rows: [(tiles: [Tile], startColumn: Int)] = {
        let all = Tile.allCases
        let userRow = all.slice(from: 0, to: 2)
        let paneRows = all.slice(from: 2, to: 17).split(into: columns) + all.slice(from: 17).split(into: columns)
        return [(userRow, columns - userRow.count)] + paneRows.map { ($0, 0) }
    }()

    enum Direction { case left, right, up, down }

    static func move(from tile: Tile?, _ direction: Direction) -> Tile {
        let order = rows.flatMap(\.tiles)
        guard let tile,
              let rowIndex = rows.firstIndex(where: { $0.tiles.contains(tile) }),
              let orderIndex = order.firstIndex(of: tile),
              let rowPosition = rows[rowIndex].tiles.firstIndex(of: tile) else {
            let start = direction == .up || direction == .left ? order.last : order.first
            return start ?? .appleId
        }

        switch direction {
        case .left, .right:
            let index = orderIndex + (direction == .left ? -1 : 1)
            return order.indices.contains(index) ? order[index] : tile
        case .up, .down:
            let targetRow = rowIndex + (direction == .up ? -1 : 1)
            guard rows.indices.contains(targetRow) else { return tile }
            let column = rows[rowIndex].startColumn + rowPosition
            let target = rows[targetRow]
            let index = min(max(column - target.startColumn, 0), target.tiles.count - 1)
            return target.tiles[index]
        }
    }
}

/// Arrow keys move the selection, Return or Space opens it, Escape clears it, and typing jumps to a pane by name
@MainActor
final class TileKeyboardNavigator {
    private weak var appState: AppState?
    private var monitor: Any?
    private var typedText = ""
    private var lastTypedAt = Date.distantPast

    init(appState: AppState) {
        self.appState = appState
    }

    func start() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            return self.handle(event) ? nil : event
        }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }

    private func handle(_ event: NSEvent) -> Bool {
        guard let appState, let window = event.window, isMainWindow(window) else { return false }
        guard event.modifierFlags.isDisjoint(with: [.command, .control, .option]) else { return false }

        // In the search field, only Down arrow is handled
        if window.firstResponder is NSText {
            guard event.keyCode == KeyCode.down else { return false }
            window.makeFirstResponder(nil)
            appState.selectedTile = TileSearch.bestMatch(for: appState.searchText, theme: appState.theme) ?? TileGrid.move(from: nil, .down)
            return true
        }

        switch event.keyCode {
        case KeyCode.left: select(TileGrid.move(from: appState.selectedTile, .left))
        case KeyCode.right: select(TileGrid.move(from: appState.selectedTile, .right))
        case KeyCode.up: select(TileGrid.move(from: appState.selectedTile, .up))
        case KeyCode.down: select(TileGrid.move(from: appState.selectedTile, .down))
        case KeyCode.returnKey, KeyCode.enter, KeyCode.space:
            guard let tile = appState.selectedTile else { return false }
            tile.open()
        case KeyCode.escape:
            guard appState.selectedTile != nil else { return false }
            appState.selectedTile = nil
        default:
            return typeSelect(event.charactersIgnoringModifiers ?? "")
        }
        return true
    }

    private func select(_ tile: Tile) {
        appState?.selectedTile = tile
    }

    private func typeSelect(_ characters: String) -> Bool {
        guard let appState, !characters.isEmpty, characters.allSatisfy({ $0.isLetter || $0.isNumber || $0 == " " }) else { return false }
        if Date().timeIntervalSince(lastTypedAt) > 1 { typedText = "" }
        lastTypedAt = Date()
        typedText += characters

        let match = Tile.allCasesSorted.first {
            appState.theme.titleFor(tile: $0).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
                .hasPrefix(typedText.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current))
        }
        if let match { select(match) }
        return true
    }

    private func isMainWindow(_ window: NSWindow) -> Bool {
        window.toolbar?.items.contains { $0 is NSSearchToolbarItem || $0.view?.firstDescendant(ofType: NSSearchField.self) != nil } ?? false
    }
}

private enum KeyCode {
    static let returnKey: UInt16 = 36
    static let enter: UInt16 = 76
    static let space: UInt16 = 49
    static let escape: UInt16 = 53
    static let left: UInt16 = 123
    static let right: UInt16 = 124
    static let down: UInt16 = 125
    static let up: UInt16 = 126
}
