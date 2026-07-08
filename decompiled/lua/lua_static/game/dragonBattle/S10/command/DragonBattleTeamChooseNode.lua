-- 巨龙S10 单个cell
local DragonBattleTeamChooseNode = class("DragonBattleTeamChooseNode", function()
    return cc.Layer:create()
end)
local DBTerritorialWarCarriageController = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageController")

function DragonBattleTeamChooseNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self, "DragonBattleTeamChooseNode.ccbi", 0, nil, true,
    nil)
    
    self:initNode()
end

function DragonBattleTeamChooseNode:refreshCell( info, idx )
    self.info = info 
    self.type = info.type
    self.idx = info.index
    self.ui.m_sprIcon:setSpriteFrame(info.pic)
    self.ui.m_lblDes:setString(info.des)
    if info.isSelected then
        self.ui.m_sprSelected:setVisible(info.isSelected == 1)
    end
    if self.type == self.CellType.ShowMark then
        self:setSwallowsTouches(true)
    end
end

function DragonBattleTeamChooseNode:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    self.CellType = self.dbs10Ctrl.ChooseCellType
end

function DragonBattleTeamChooseNode:setBgVisible(isVisible)
    self.ui.m_sprBg:setVisible(isVisible)
end

function DragonBattleTeamChooseNode:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    if touchInside(self.ui.m_sprIcon, x, y) then
        return true
    end
    return false
end

function DragonBattleTeamChooseNode:onTouchMoved(x, y)
    
end

function DragonBattleTeamChooseNode:onTouchEnded(x, y)
    if  isTouchInside(self.ui.m_sprIcon, x, y) 
    and ccpDistance(self.touchPoint, ccp(x, y)) <= 10  then
        if self.type == self.CellType.ChooseTeam 
        or self.type == self.CellType.ChooseTroop then
            if self.type == self.CellType.ChooseTroop 
            and self.idx == atoi(self.info.curTroop) then
                -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000344"))
                gNotifierCenter:trigger("MsgDragonBattleS10SetTroop", {})
                return
            end
            local function confirm()
                self.dbs10Ctrl:sendCmdChoose(self.type, self.idx, self.info)
            end
            local chooseName = self.dbs10Ctrl:getChooseName(self.type, self.idx)
            local chooseTip = self.type == self.CellType.ChooseTroop and getLang("52665919") or getLang("52045247")
            YesNoDialog:show(chooseTip .. chooseName , confirm)
        elseif self.type == self.CellType.AddMark then
            local param = {
                index = self.idx,
            }
            gNotifierCenter:trigger("MsgDragonBattleAddMarkFinish", param)
        elseif self.type == self.CellType.ShowMark then
            local point = WorldController:call("getPointByIndex", atoi(self.info.pointId))
            if SceneController:call("getCurrentSceneId") == 11 then
                PopupViewController:call("removeAllPopupView")
                if not string.isNilOrEmpty(self.info.carriageUuid) then
                    DBTerritorialWarCarriageController.getInstance():gotoWorldDBTWCarriage(nil, self.info)
                else
                    WorldMapView:call("gotoTilePoint", point)
                end
            end
        end
    end
end

return DragonBattleTeamChooseNode