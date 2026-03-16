// MARK: - 嵌套类型
// 在类型内部定义嵌套的类型

// ====================
// 嵌套类型基础 - Swift 1.0
// ====================
// Swift 支持在类型内部定义嵌套的枚举、结构体和类

struct BlackjackCard {
    /// 嵌套枚举 - 花色
    enum Suit: Character {
        case spades = "♠"
        case hearts = "♥"
        case diamonds = "♦"
        case clubs = "♣"
    }

    /// 嵌套枚举 - 点数
    enum Rank: Int {
        case two = 2, three, four, five, six, seven, eight, nine, ten
        case jack, queen, king, ace

        /// 点数值
        var values: [Int] {
            switch self {
            case .ace: return [1, 11]
            case .jack, .queen, .king: return [10]
            default: return [self.rawValue]
            }
        }
    }

    /// 花色
    let suit: Suit
    /// 点数
    let rank: Rank

    /// 计算描述
    var description: String {
        var output = "点数："
        output += rank.values.count > 1 ? "\(rank.values.first!) 或 \(rank.values.last!)" : "\(rank.values.first!)"
        output += " 花色：\(suit.rawValue)"
        return output
    }
}

let aceOfSpades = BlackjackCard(suit: .spades, rank: .ace)
print(aceOfSpades.description)

// ====================
// 引用嵌套类型 - Swift 1.0
// ====================
// 在外部使用嵌套类型时，需要使用完整路径

let heartsSymbol = BlackjackCard.Suit.hearts.rawValue
print("红心符号: \(heartsSymbol)")

// ====================
// 嵌套类型的实际应用 - Swift 1.0
// ====================

/// 游戏角色
class GameCharacter {
    /// 嵌套枚举 - 角色类型
    enum CharacterType {
        case warrior      // 战士
        case mage         // 法师
        case archer       // 弓箭手

        var baseHealth: Int {
            switch self {
            case .warrior: return 100
            case .mage: return 60
            case .archer: return 80
            }
        }

        var baseAttack: Int {
            switch self {
            case .warrior: return 15
            case .mage: return 25
            case .archer: return 20
            }
        }
    }

    /// 嵌套枚举 - 状态
    enum Status {
        case normal
        case poisoned
        case stunned
        case invincible
    }

    /// 嵌套结构体 - 属性
    struct Attributes {
        var strength: Int
        var agility: Int
        var intelligence: Int

        var description: String {
            return "力量:\(strength) 敏捷:\(agility) 智力:\(intelligence)"
        }
    }

    let type: CharacterType
    var status: Status
    var attributes: Attributes
    var health: Int

    init(type: CharacterType, attributes: Attributes) {
        self.type = type
        self.attributes = attributes
        self.status = .normal
        self.health = type.baseHealth
    }

    func describe() {
        print("角色类型: \(type)")
        print("状态: \(status)")
        print("属性: \(attributes.description)")
        print("生命值: \(health)")
    }
}

let warrior = GameCharacter(
    type: .warrior,
    attributes: GameCharacter.Attributes(strength: 10, agility: 5, intelligence: 3)
)
warrior.describe()

// ====================
// 多层嵌套类型 - Swift 1.0
// ====================

struct ChessGame {
    /// 棋子颜色
    enum Color {
        case white, black
    }

    /// 棋子类型
    enum Piece {
        case king
        case queen
        case rook
        case bishop
        case knight
        case pawn

        var symbol: String {
            switch self {
            case .king: return "王"
            case .queen: return "后"
            case .rook: return "车"
            case .bishop: return "象"
            case .knight: return "马"
            case .pawn: return "兵"
            }
        }
    }

    /// 位置
    struct Position {
        let row: Int
        let column: Int

        var isValid: Bool {
            return row >= 0 && row < 8 && column >= 0 && column < 8
        }
    }

    /// 棋盘上的棋子
    struct BoardPiece {
        let piece: Piece
        let color: Color
        let position: Position
    }

    var pieces: [BoardPiece] = []

    mutating func addPiece(_ piece: Piece, color: Color, at position: Position) {
        guard position.isValid else { return }
        pieces.append(BoardPiece(piece: piece, color: color, position: position))
    }
}

var game = ChessGame()
game.addPiece(.king, color: .white, at: ChessGame.Position(row: 0, column: 4))
game.addPiece(.queen, color: .black, at: ChessGame.Position(row: 7, column: 3))

print("\n嵌套类型示例完成")
