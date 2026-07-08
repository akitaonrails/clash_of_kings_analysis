--@Description: 进击营地数据类
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-08 15:48:34

local superClass = Drequire("game.knightActivity.KnightActControllerTemplate")
local MassCampController = class("MassCampController",superClass)

local __instance = nil
function MassCampController:getInstance( )
    if __instance == nil then
        __instance = MassCampController.new()
    end
    return __instance
end

function MassCampController:ctor( )
    self.super:ctor()
    self._maxScore = 0 --当前集结胜利获取到的分数
    self._maxLevel = 0 --当前集结胜利的最高等级    
end

function MassCampController:purge( )
    self.super:purge()
    __instance = nil
end

--打开主界面
function MassCampController:openMainView( )
    --nothing
end

--解析积分界面数据
function MassCampController:parsePanelData(data)
    self._maxScore = atoi(data.panelInfo.maxScore)
    self._maxLevel = atoi(data.panelInfo.maxLevel)
end

--返回积分面板节点
function MassCampController:getScoreViewNode(viewSize)
    local node = Drequire("game.knightActivity.massCamp.MCScoreViewNode"):create(self,viewSize)
    return node
end

--查找世界超级营地坐标并跳转
function MassCampController:findCampIndexAndGo(lv)
    local SUPER_CAMP = 10 -- 超级营地类型    
	local cmd = Drequire("game.command.IFFindResTileCmd").create(SUPER_CAMP, lv, "")
    cmd:send()
end
return MassCampController