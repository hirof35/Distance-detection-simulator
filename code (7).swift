import Foundation

struct Point {
    var x: Double
    var y: Double
}

struct DetectedObject {
    let id: String
    let distance: Double
    let angleDegrees: Double
}

class DistanceSensor {
    let position: Point
    let maxRange: Double
    let fovDegrees: Double // 視野角

    init(position: Point, maxRange: Double, fovDegrees: Double) {
        self.position = position
        self.maxRange = maxRange
        self.fovDegrees = fovDegrees
    }

    /// 複数の物体をスキャンし、検知範囲内の物体を距離が近い順に返す
    func scan(targets: [String: Point]) -> [DetectedObject] {
        var results: [DetectedObject] = []

        for (id, targetPos) in targets {
            let dx = targetPos.x - position.x
            let dy = targetPos.y - position.y
            let distance = hypot(dx, dy)

            // 距離判定
            guard distance <= maxRange else { continue }

            // 角度判定 (正面を0度とする)
            let angleRad = atan2(dx, dy)
            let angleDeg = angleRad * 180.0 / .pi

            if abs(angleDeg) <= fovDegrees / 2.0 {
                // センサーノイズを付加 (±0.02m)
                let noise = Double.random(in: -0.02...0.02)
                let measured = max(0, distance + noise)
                results.append(DetectedObject(id: id, distance: measured, angleDegrees: angleDeg))
            }
        }

        // 近い順にソートして返す
        return results.sorted { $0.distance < $1.distance }
    }
}

// --- 実行シミュレーション ---
let lidar = DistanceSensor(position: Point(x: 0, y: 0), maxRange: 10.0, fovDegrees: 120.0)

var environment: [String: Point] = [
    "歩行者A": Point(x: 2.0, y: 4.0),
    "壁":     Point(x: 0.0, y: 8.5),
    "死角の車": Point(x: 5.0, y: 1.0), // 視野角外
    "遠くの木": Point(x: 0.0, y: 15.0) // 距離外
]

print("--- スキャン結果 ---")
let detectedItems = lidar.scan(targets: environment)
for item in detectedItems {
    print(String(format: "対象: %-6@ | 距離: %.2f m | 角度: %+.1f°", item.id, item.distance, item.angleDegrees))
}
