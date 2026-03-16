// MARK: - @GestureState 属性包装器
// 用于在手势过程中临时保存状态
// 手势结束后自动重置为初始值

import SwiftUI

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 @GestureState 知识点                                      │
├─────────────────────────────────────────────────────────────┤
│ 定义：@GestureState 用于手势期间的临时状态管理               │
│                                                             │
│ 特点：                                                      │
│ 1. 自动重置：手势结束后自动恢复初始值                        │
│ 2. 高性能：不会触发完整视图重建                              │
│ 3. 临时性：只在手势进行期间保持值                            │
│ 4. 配合 .updating() 修饰符使用                              │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 基础示例：拖拽手势

struct GestureStateBasicDemo: View {
    @GestureState private var offset = CGSize.zero
    @State private var finalOffset = CGSize.zero
    
    var body: some View {
        VStack {
            Text("拖拽灰色方块")
                .font(.headline)
            
            Circle()
                .fill(Color.gray)
                .frame(width: 100, height: 100)
                .offset(
                    x: finalOffset.width + offset.width,
                    y: finalOffset.height + offset.height
                )
                .gesture(
                    DragGesture()
                        .updating($offset) { value, state, _ in
                            // 手势进行中：更新 offset
                            state = value.translation
                        }
                        .onEnded { value in
                            // 手势结束：保存最终位置
                            finalOffset.width += value.translation.width
                            finalOffset.height += value.translation.height
                        }
                )
            
            Text("当前偏移: \(Int(offset.width)), \(Int(offset.height))")
                .font(.caption)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - @GestureState 工作原理

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 @GestureState 工作流程                                    │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 手势生命周期：                                              │
│                                                             │
│ 1. 手势开始                                                 │
│    └─ @GestureState 开始更新                                │
│                                                             │
│ 2. 手势进行中                                               │
│    └─ .updating() 持续被调用                                │
│    └─ @GestureState 值持续变化                              │
│    └─ 视图实时更新（但不触发完整重建）                      │
│                                                             │
│ 3. 手势结束                                                 │
│    └─ .onEnded() 被调用                                     │
│    └─ @GestureState 自动重置为初始值                        │
│                                                             │
│ ┌─────────────────────────────────────────────────────┐    │
│ │ 时间线                                              │    │
│ │ ──────────────────────────────────────────────────► │    │
│ │                                                     │    │
│ │ @GestureState: 0 ──► 10 ──► 20 ──► 15 ──► 0       │    │
│ │                ↑                        ↑          │    │
│ │            手势开始                  手势结束       │    │
│ │                                     (自动重置)      │    │
│ └─────────────────────────────────────────────────────┘    │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 缩放手势

struct MagnificationGestureDemo: View {
    @GestureState private var scale: CGFloat = 1.0
    @State private var finalScale: CGFloat = 1.0
    
    var body: some View {
        VStack {
            Text("双指缩放图片")
                .font(.headline)
            
            Image(systemName: "photo")
                .resizable()
                .frame(width: 150, height: 150)
                .scaleEffect(finalScale * scale)
                .gesture(
                    MagnificationGesture()
                        .updating($scale) { value, state, _ in
                            state = value
                        }
                        .onEnded { value in
                            finalScale *= value
                        }
                )
            
            Text("缩放: \(String(format: "%.2f", finalScale * scale))")
                .font(.caption)
        }
    }
}

// MARK: - 旋转手势

struct RotationGestureDemo: View {
    @GestureState private var angle: Angle = .zero
    @State private var finalAngle: Angle = .zero
    
    var body: some View {
        VStack {
            Text("双指旋转")
                .font(.headline)
            
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 150, height: 150)
                .rotationEffect(finalAngle + angle)
                .gesture(
                    RotationGesture()
                        .updating($angle) { value, state, _ in
                            state = value
                        }
                        .onEnded { value in
                            finalAngle += value
                        }
                )
            
            Text("角度: \(Int((finalAngle + angle).degrees))°")
                .font(.caption)
        }
    }
}

// MARK: - 组合手势

struct CombinedGestureDemo: View {
    @GestureState private var magnification: CGFloat = 1.0
    @GestureState private var rotation: Angle = .zero
    
    @State private var finalScale: CGFloat = 1.0
    @State private var finalRotation: Angle = .zero
    @State private var finalOffset: CGSize = .zero
    
    var body: some View {
        VStack {
            Text("组合手势：拖拽 + 缩放 + 旋转")
                .font(.headline)
            
            Image(systemName: "star.fill")
                .font(.system(size: 80))
                .foregroundColor(.yellow)
                .scaleEffect(finalScale * magnification)
                .rotationEffect(finalRotation + rotation)
                .offset(finalOffset)
                .gesture(
                    SimultaneousGesture(
                        SimultaneousGesture(
                            MagnificationGesture()
                                .updating($magnification) { value, state, _ in
                                    state = value
                                }
                                .onEnded { value in
                                    finalScale *= value
                                },
                            
                            RotationGesture()
                                .updating($rotation) { value, state, _ in
                                    state = value
                                }
                                .onEnded { value in
                                    finalRotation += value
                                }
                        ),
                        DragGesture()
                            .onEnded { value in
                                finalOffset.width += value.translation.width
                                finalOffset.height += value.translation.height
                            }
                    )
                )
            
            Button("重置") {
                finalScale = 1.0
                finalRotation = .zero
                finalOffset = .zero
            }
            .padding()
        }
    }
}

// MARK: - 长按手势

struct LongPressGestureDemo: View {
    @GestureState private var isPressing = false
    @State private var isCompleted = false
    
    var body: some View {
        VStack {
            Text("长按下方按钮")
                .font(.headline)
            
            Circle()
                .fill(isPressing ? Color.red : Color.blue)
                .frame(width: 100, height: 100)
                .overlay(
                    Text(isPressing ? "按住..." : "长按")
                        .foregroundColor(.white)
                )
                .scaleEffect(isPressing ? 1.2 : 1.0)
                .animation(.easeInOut, value: isPressing)
                .gesture(
                    LongPressGesture(minimumDuration: 2.0)
                        .updating($isPressing) { currentState, gestureState, _ in
                            gestureState = currentState
                        }
                        .onEnded { _ in
                            isCompleted = true
                        }
                )
            
            if isCompleted {
                Text("长按完成！")
                    .foregroundColor(.green)
            }
        }
    }
}

// MARK: - 实际应用：卡片滑动删除

struct SwipeToDeleteDemo: View {
    @GestureState private var offset: CGFloat = 0
    @State private var items = ["项目 1", "项目 2", "项目 3", "项目 4"]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(items, id: \.self) { item in
                    SwipeableRow(item: item) {
                        withAnimation {
                            items.removeAll { $0 == item }
                        }
                    }
                }
            }
            .navigationTitle("滑动删除")
        }
    }
}

struct SwipeableRow: View {
    let item: String
    let onDelete: () -> Void
    
    @GestureState private var offset: CGFloat = 0
    @State private var isSwiped = false
    
    var body: some View {
        ZStack {
            // 删除背景
            HStack {
                Spacer()
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.white)
                        .padding()
                }
            }
            .background(Color.red)
            
            // 内容
            HStack {
                Text(item)
                Spacer()
            }
            .padding()
            .background(Color.white)
            .offset(x: offset)
            .gesture(
                DragGesture()
                    .updating($offset) { value, state, _ in
                        if value.translation.width < 0 {
                            state = value.translation.width
                        }
                    }
                    .onEnded { value in
                        if value.translation.width < -100 {
                            withAnimation {
                                isSwiped = true
                            }
                        }
                    }
            )
        }
    }
}

// MARK: - @GestureState vs @State

/*
┌─────────────────────────────────────────────────────────────┐
│ 🔍 @GestureState vs @State 对比                              │
├──────────────────┬──────────────────┬───────────────────────┤
│ 特性             │ @GestureState    │ @State                │
├──────────────────┼──────────────────┼───────────────────────┤
│ 自动重置         │ 是（手势结束）   │ 否                    │
│ 性能             │ 更高（局部更新） │ 完整视图重建          │
│ 使用场景         │ 手势临时状态     │ 持久状态              │
│ 初始化           │ 必须有初始值     │ 必须有初始值          │
│ 配合修饰符       │ .updating()      │ 直接赋值              │
│ 生命周期         │ 手势期间         │ 视图生命周期          │
└──────────────────┴──────────────────┴───────────────────────┘
*/

// MARK: - 常见陷阱

/*
┌─────────────────────────────────────────────────────────────┐
│ ⚠️ @GestureState 常见陷阱                                    │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 1. 在 .updating 中修改 @State                               │
│    ❌ .updating($gestureState) { _, _, _ in                 │
│          someState = newValue  // 可能导致性能问题          │
│        }                                                   │
│    ✅ 只在 .updating 中更新 @GestureState                   │
│       在 .onEnded 中更新 @State                             │
│                                                             │
│ 2. 忘记手势结束后保存状态                                   │
│    ❌ 只有 @GestureState，没有 @State 保存最终值            │
│    ✅ 用 @State 保存最终状态，@GestureState 只用于动画      │
│                                                             │
│ 3. 在 .updating 中执行耗时操作                              │
│    ❌ .updating 中进行网络请求或复杂计算                    │
│    ✅ .updating 应该轻量快速                                │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ @GestureState 要点总结                                    │
├─────────────────────────────────────────────────────────────┤
│ 1. 用于手势期间的临时状态管理                                │
│ 2. 手势结束后自动重置为初始值                                │
│ 3. 配合 .updating() 修饰符使用                               │
│ 4. 使用 @State 保存最终状态                                  │
│ 5. 支持拖拽、缩放、旋转、长按等手势                          │
│ 6. 可以组合多个手势同时使用                                  │
└─────────────────────────────────────────────────────────────┘
*/
