

local BallGameConst = BallGameConst or {}
BallGameConst.ROW = 16
BallGameConst.COLUMN = 11
BallGameConst.TILE_HEIGHT = 50
BallGameConst.TILE_WIDTH = 54
BallGameConst.TOUCH_DIS = 25
BallGameConst.PLAYER_MOVE_TIME = 0.1--走每个格子的时间
BallGameConst.DIRECT = {
    UP = 1,
    DOWN = 2,
    LEFT = 3,
    RIGHT = 4
}
--游戏失败条件类型
BallGameConst.FAILED = {
    TYPE_1 = "1",--无
    TYPE_2 = "2",--超过限制步数
    TYPE_3 = "3",--超过限制时间
}
--游戏胜利条件类型
BallGameConst.WIN = {
    TYPE_1 = "1",--涂满格子
}
BallGameConst.TILE = {
    TYPE_0 = "0",--空地
    TYPE_1 = "1",--地砖
}
BallGameConst.COLLISION= {
    TYPE_0 = "0",--可通过
    TYPE_1 = "1",--不可通过占位
    TYPE_255 = "255",--不可通过
}


return BallGameConst