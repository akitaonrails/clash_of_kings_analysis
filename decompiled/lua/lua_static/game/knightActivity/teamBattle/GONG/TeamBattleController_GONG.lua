
--@Description: 组队训练赛数据类
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-10 15:44:13

local superClass = Drequire("game.knightActivity.KnightActControllerTemplate")
local TeamBattleManager = Drequire("game.knightActivity.teamBattle.TeamBattleManager")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local TeamBattleController_GONG = class("TeamBattleController_GONG",superClass,TeamBattleManager)

local __instance = nil
function TeamBattleController_GONG:getInstance( )
    if __instance == nil then
        __instance = TeamBattleController_GONG.new()
    end
    return __instance
end

function TeamBattleController_GONG:purge( )
    self.super:purge()
    self:purge2()
    __instance = nil
end

function TeamBattleController_GONG:ctor( )
    -- dump("hxq TeamBattleController_GONG:ctor")
    self.super:ctor()
    self:ctor2()
end

--解析积分界面数据
function TeamBattleController_GONG:parsePanelData(data)
    --转调父类TeamBattleManager中统一处理
    self:parseBattleBaseData(data)   
end

--打开组队界面
function TeamBattleController_GONG:openMainView( )
    local view = Drequire("game.knightActivity.teamBattle.TeamInviteView"):create(__instance)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--返回积分面板节点
function TeamBattleController_GONG:getScoreViewNode(viewSize)
    local node = Drequire("game.knightActivity.teamBattle.KnightTeamScoreViewNode"):create(self,viewSize)
    return node
end

return TeamBattleController_GONG