package main

import (
	"fmt"
	"math"
	"math/rand"
	"time"
)

// 音速 (m/s)
const SpeedOfSound = 343.0

type Vector2D struct {
	X, Y float64
}

type Sensor struct {
	Pos      Vector2D
	MaxRange float64 // メートル
}

// 物体までの距離を測定する（往復時間から計算）
func (s *Sensor) MeasureDistance(target Vector2D) (float64, bool) {
	// 実際の直線距離
	dx := target.X - s.Pos.X
	dy := target.Y - s.Pos.Y
	actualDist := math.Hypot(dx, dy)

	if actualDist > s.MaxRange {
		return 0, false
	}

	// 往復にかかる時間 (秒) = (距離 * 2) / 音速
	roundTripSec := (actualDist * 2) / SpeedOfSound

	// センサーの誤差ノイズ (±0.5cm)
	noise := (rand.Float64() - 0.5) * 0.01
	measuredDist := (roundTripSec*SpeedOfSound)/2 + noise

	return measuredDist, true
}

func main() {
	sensor := Sensor{Pos: Vector2D{X: 0, Y: 0}, MaxRange: 5.0}
	// 最初は遠くにあり、徐々に近づいてくる物体
	target := Vector2D{X: 0, Y: 6.0}

	ticker := time.NewTicker(500 * time.Millisecond)
	defer ticker.Stop()

	fmt.Println("=== 超音波距離センサー シミュレーション開始 ===")
	for i := 0; i < 12; i++ {
		<-ticker.C
		target.Y -= 0.5 // 0.5mずつ接近

		dist, detected := sensor.MeasureDistance(target)
		if detected {
			alert := ""
			if dist < 1.0 {
				alert = " [警告: 接近しすぎです！]"
			}
			fmt.Printf("物体座標(%.1f, %.1f) -> 検知距離: %.3f m%s\n", target.X, target.Y, dist, alert)
		} else {
			fmt.Printf("物体座標(%.1f, %.1f) -> 検知範囲外\n", target.X, target.Y)
		}
	}
}
