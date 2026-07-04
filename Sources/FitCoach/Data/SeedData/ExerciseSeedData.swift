import Foundation

struct ExerciseSeedDefinition {
    let name: String
    let englishName: String
    let muscleGroups: [MuscleGroup]
    let equipment: [Equipment]
    let difficulty: ExerciseDifficulty
    let isHighImpact: Bool

    func makeEntity() -> ExerciseEntity {
        ExerciseEntity(
            name: name,
            englishName: englishName,
            muscleGroups: muscleGroups,
            equipment: equipment,
            difficulty: difficulty,
            instructions: [
                "先确认动作范围在舒适区间，不追求速度。",
                "保持核心稳定，动作过程均匀呼吸。",
                "如果出现疼痛或明显不适，请停止并选择替代动作。"
            ],
            commonMistakes: [
                "为了完成次数而牺牲动作质量。",
                "耸肩、塌腰或借力过多。",
                "休息不足时继续提高强度。"
            ],
            contraindications: isHighImpact ? ["膝盖不适或近期下肢疼痛时谨慎选择。"] : [],
            isHighImpact: isHighImpact
        )
    }
}

enum ExerciseSeedData {
    static let definitions: [ExerciseSeedDefinition] = [
        make("肩部环绕热身", "Shoulder Circles", [.mobility, .shoulders], [.bodyweight], .easy),
        make("猫牛式", "Cat Cow", [.mobility, .core], [.yogaMat, .bodyweight], .easy),
        make("髋关节绕环", "Hip Circles", [.mobility, .glutes], [.bodyweight], .easy),
        make("开合步热身", "Step Jack", [.fullBody], [.bodyweight], .easy),
        make("原地高抬腿", "High Knees", [.fullBody, .legs], [.bodyweight], .normal, highImpact: true),
        make("动态弓步拉伸", "Dynamic Lunge Stretch", [.legs, .glutes, .mobility], [.bodyweight], .normal),
        make("跪姿俯卧撑", "Knee Push Up", [.chest, .arms, .core], [.bodyweight, .yogaMat], .easy),
        make("标准俯卧撑", "Push Up", [.chest, .arms, .core], [.bodyweight], .normal),
        make("上斜俯卧撑", "Incline Push Up", [.chest, .arms], [.bodyweight, .bench], .easy),
        make("窄距俯卧撑", "Close Grip Push Up", [.chest, .arms], [.bodyweight], .hard),
        make("哑铃卧推", "Dumbbell Bench Press", [.chest, .arms], [.dumbbell, .bench], .normal),
        make("杠铃卧推", "Barbell Bench Press", [.chest, .arms], [.barbell, .bench], .hard),
        make("哑铃飞鸟", "Dumbbell Fly", [.chest], [.dumbbell, .bench], .normal),
        make("绳索夹胸", "Cable Fly", [.chest], [.cable], .normal),
        make("器械推胸", "Machine Chest Press", [.chest, .arms], [.machine], .easy),
        make("弹力带推胸", "Band Chest Press", [.chest, .arms], [.resistanceBand], .easy),
        make("弹力带划船", "Band Row", [.back, .arms], [.resistanceBand], .easy),
        make("单臂哑铃划船", "One Arm Dumbbell Row", [.back, .arms], [.dumbbell, .bench], .normal),
        make("坐姿绳索划船", "Seated Cable Row", [.back, .arms], [.cable], .normal),
        make("高位下拉", "Lat Pulldown", [.back, .arms], [.machine], .normal),
        make("引体向上", "Pull Up", [.back, .arms], [.pullUpBar, .bodyweight], .hard),
        make("反向划船", "Inverted Row", [.back, .arms], [.bodyweight], .hard),
        make("杠铃划船", "Barbell Row", [.back, .arms], [.barbell], .hard),
        make("俯身哑铃划船", "Bent Over Dumbbell Row", [.back, .arms], [.dumbbell], .normal),
        make("弹力带面拉", "Band Face Pull", [.back, .shoulders], [.resistanceBand], .easy),
        make("哑铃推举", "Dumbbell Shoulder Press", [.shoulders, .arms], [.dumbbell], .normal),
        make("坐姿哑铃推举", "Seated Dumbbell Press", [.shoulders, .arms], [.dumbbell, .bench], .normal),
        make("杠铃推举", "Barbell Overhead Press", [.shoulders, .arms, .core], [.barbell], .hard),
        make("哑铃侧平举", "Dumbbell Lateral Raise", [.shoulders], [.dumbbell], .normal),
        make("弹力带侧平举", "Band Lateral Raise", [.shoulders], [.resistanceBand], .easy),
        make("俯身反向飞鸟", "Reverse Fly", [.shoulders, .back], [.dumbbell], .normal),
        make("器械肩推", "Machine Shoulder Press", [.shoulders, .arms], [.machine], .easy),
        make("哑铃弯举", "Dumbbell Curl", [.arms], [.dumbbell], .easy),
        make("杠铃弯举", "Barbell Curl", [.arms], [.barbell], .normal),
        make("弹力带弯举", "Band Curl", [.arms], [.resistanceBand], .easy),
        make("锤式弯举", "Hammer Curl", [.arms], [.dumbbell], .normal),
        make("绳索下压", "Cable Triceps Pushdown", [.arms], [.cable], .normal),
        make("椅上臂屈伸", "Bench Dip", [.arms, .chest], [.bench, .bodyweight], .normal),
        make("哑铃颈后臂屈伸", "Overhead Triceps Extension", [.arms], [.dumbbell], .normal),
        make("平板支撑", "Plank", [.core], [.bodyweight, .yogaMat], .easy),
        make("侧平板支撑", "Side Plank", [.core], [.bodyweight, .yogaMat], .normal),
        make("死虫", "Dead Bug", [.core], [.bodyweight, .yogaMat], .easy),
        make("鸟狗", "Bird Dog", [.core, .glutes], [.bodyweight, .yogaMat], .easy),
        make("卷腹", "Crunch", [.core], [.bodyweight, .yogaMat], .easy),
        make("反向卷腹", "Reverse Crunch", [.core], [.bodyweight, .yogaMat], .normal),
        make("俄罗斯转体", "Russian Twist", [.core], [.bodyweight], .normal),
        make("登山者", "Mountain Climber", [.core, .fullBody], [.bodyweight], .normal, highImpact: true),
        make("臀桥", "Glute Bridge", [.glutes, .legs], [.bodyweight, .yogaMat], .easy),
        make("单腿臀桥", "Single Leg Glute Bridge", [.glutes, .legs], [.bodyweight, .yogaMat], .normal),
        make("弹力带臀桥", "Band Glute Bridge", [.glutes], [.resistanceBand, .yogaMat], .easy),
        make("壶铃摆动", "Kettlebell Swing", [.glutes, .legs, .fullBody], [.kettlebell], .hard),
        make("徒手深蹲", "Bodyweight Squat", [.legs, .glutes], [.bodyweight], .easy),
        make("杯式深蹲", "Goblet Squat", [.legs, .glutes], [.dumbbell, .kettlebell], .normal),
        make("杠铃深蹲", "Barbell Squat", [.legs, .glutes], [.barbell], .hard),
        make("坐姿腿举", "Leg Press", [.legs, .glutes], [.machine], .normal),
        make("箭步蹲", "Lunge", [.legs, .glutes], [.bodyweight], .normal),
        make("保加利亚分腿蹲", "Bulgarian Split Squat", [.legs, .glutes], [.dumbbell, .bench], .hard),
        make("台阶上步", "Step Up", [.legs, .glutes], [.bodyweight, .bench], .normal),
        make("罗马尼亚硬拉", "Romanian Deadlift", [.legs, .glutes, .back], [.dumbbell, .barbell], .hard),
        make("哑铃硬拉", "Dumbbell Deadlift", [.legs, .glutes, .back], [.dumbbell], .normal),
        make("腿弯举", "Leg Curl", [.legs], [.machine], .normal),
        make("腿屈伸", "Leg Extension", [.legs], [.machine], .normal),
        make("提踵", "Calf Raise", [.calves], [.bodyweight, .dumbbell], .easy),
        make("坐姿提踵", "Seated Calf Raise", [.calves], [.machine], .normal),
        make("波比跳", "Burpee", [.fullBody], [.bodyweight], .hard, highImpact: true),
        make("深蹲跳", "Jump Squat", [.legs, .glutes], [.bodyweight], .hard, highImpact: true),
        make("开合跳", "Jumping Jack", [.fullBody], [.bodyweight], .easy, highImpact: true),
        make("熊爬", "Bear Crawl", [.fullBody, .core], [.bodyweight], .hard),
        make("农夫行走", "Farmer Carry", [.fullBody, .core], [.dumbbell, .kettlebell], .normal),
        make("战绳", "Battle Rope", [.fullBody, .arms], [.machine], .hard),
        make("划船机", "Row Erg", [.fullBody, .back], [.machine], .normal),
        make("椭圆机", "Elliptical", [.fullBody], [.machine], .easy),
        make("快走", "Brisk Walk", [.fullBody], [.bodyweight], .easy),
        make("瑜伽婴儿式", "Child Pose", [.mobility], [.yogaMat, .bodyweight], .easy),
        make("胸椎旋转", "Thoracic Rotation", [.mobility, .back], [.yogaMat, .bodyweight], .easy),
        make("髋屈肌拉伸", "Hip Flexor Stretch", [.mobility, .legs], [.yogaMat, .bodyweight], .easy),
        make("腘绳肌拉伸", "Hamstring Stretch", [.mobility, .legs], [.yogaMat, .bodyweight], .easy),
        make("小腿拉伸", "Calf Stretch", [.mobility, .calves], [.bodyweight], .easy),
        make("肩后侧拉伸", "Rear Shoulder Stretch", [.mobility, .shoulders], [.bodyweight], .easy),
        make("弹力带肩外旋", "Band External Rotation", [.shoulders, .mobility], [.resistanceBand], .easy),
        make("靠墙天使", "Wall Angel", [.mobility, .shoulders, .back], [.bodyweight], .easy),
        make("箱式呼吸放松", "Box Breathing", [.mobility], [.bodyweight], .easy)
    ]

    static func makeEntities() -> [ExerciseEntity] {
        definitions.map { $0.makeEntity() }
    }

    private static func make(
        _ name: String,
        _ englishName: String,
        _ muscleGroups: [MuscleGroup],
        _ equipment: [Equipment],
        _ difficulty: ExerciseDifficulty,
        highImpact: Bool = false
    ) -> ExerciseSeedDefinition {
        ExerciseSeedDefinition(
            name: name,
            englishName: englishName,
            muscleGroups: muscleGroups,
            equipment: equipment,
            difficulty: difficulty,
            isHighImpact: highImpact
        )
    }
}
