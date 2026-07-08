

local SmallBallGameConst = SmallBallGameConst or {}
SmallBallGameConst.ROW = 16
SmallBallGameConst.COLUMN = 11
SmallBallGameConst.TILE_HEIGHT = 50
SmallBallGameConst.TILE_WIDTH = 54
SmallBallGameConst.TOUCH_DIS = 25
SmallBallGameConst.PLAYER_MOVE_TIME = 0.1--走每个格子的时间
SmallBallGameConst.DIRECT = {
    UP = 1,
    DOWN = 2,
    LEFT = 3,
    RIGHT = 4
}
--游戏失败条件类型
SmallBallGameConst.FAILED = {
    TYPE_1 = "1",--无
    TYPE_2 = "2",--超过限制步数
    TYPE_3 = "3",--超过限制时间
}
--游戏胜利条件类型
SmallBallGameConst.WIN = {
    TYPE_1 = "1",--涂满格子
}
SmallBallGameConst.TILE = {
    TYPE_0 = "0",--空地
    TYPE_1 = "1",--地砖
}
SmallBallGameConst.COLLISION= {
    TYPE_0 = "0",--可通过
    TYPE_1 = "1",--不可通过占位
    TYPE_255 = "255",--不可通过
}


return SmallBallGameConst