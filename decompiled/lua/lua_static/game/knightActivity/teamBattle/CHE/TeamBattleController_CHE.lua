--@Description: 组队训练赛数据类
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-02 11:49:04

local superClass = Drequire("game.knightActivity.KnightActControllerTemplate")
local TeamBattleManager = Drequire("game.knightActivity.teamBattle.TeamBattleManager")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local TeamBattleController_CHE = class("TeamBattleController_CHE",superClass,TeamBattleManager)

local __instance = nil
function TeamBattleController_CHE:getInstance( )
    if __instance == nil then
        __instance = TeamBattleController_CHE.new()
    end
    return __instance
end

function TeamBattleController_CHE:purge( )
    self.super:purge()
    self:purge2()
    __instance = nil
end

function TeamBattleController_CHE:ctor( )
    -- dump("hxq TeamBattleController_CHE:ctor")
    self.super:ctor()
    self:ctor2()
end

--打开组队界面
function TeamBattleController_CHE:openMainView( )
    local view = Drequire("game.knightActivity.teamBattle.TeamInviteView"):create(__instance)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--解析积分界面数据
function TeamBattleController_CHE:parsePanelData(data)
    --转调父类TeamBattleManager中统一处理
    self:parseBattleBaseData(data)   
end

--返回积分面板节点
function TeamBattleController_CHE:getScoreViewNode(viewSize)
    local node = Drequire("game.knightActivity.teamBattle.KnightTeamScoreViewNode"):create(self,viewSize)
    return node
end

return TeamBattleController_CHE