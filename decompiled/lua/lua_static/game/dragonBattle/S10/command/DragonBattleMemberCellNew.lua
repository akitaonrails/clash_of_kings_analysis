-- 巨龙S10 新出战管理cell
local DragonBattleMemberCellNew = class("DragonBattleMemberCellNew",
    function()
        return cc.Layer:create()
    end
)

function DragonBattleMemberCellNew:create(param)
    local view = DragonBattleMemberCellNew.new()
    Drequire("game.dragonBattle.S10.command.DragonBattleMemberCellNew_ui"):create(view, 1)
    if view:initNode(param) then
        return view
    end
end

function DragonBattleMemberCellNew:initNode(param)
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
    self.CellType = self.dbs10Ctrl.ChooseCellType
    return true
end

function DragonBattleMemberCellNew:setData(param)
    -- dump(param, "DragonBattleMemberCellNew", 10)
    self.param = param
    self.isPlayoff = self.dbs10Ctrl.isPlayoff
    self.isFight = atoi(param.fight)
    local battleInfo = self.dbs11Ctrl:getBattleInfo()
    self.champion = battleInfo and atoi(battleInfo.champion) or 0
    local canOpDaysChampion = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S13", "k10"))
	local canOpDays = self.champion == 1 and canOpDaysChampion or atoi(ActivityController:call("getInstance"):getProperty("wa_info_k9"))
    local matchNum = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k22"));

    self.ui.m_powerTxt:setString(CC_ITOA_K(atoi(param.power)))
    local nameStr = param.name or ""
    if string.len(nameStr) > 8 then
        nameStr = CCCommonUtilsForLua:call("subStrByUtf8", nameStr, 0, 8)
        nameStr = nameStr .. "..."
    end
    if not string.isNilOrEmpty(param.abbr) then
        nameStr = string.format("(%s)%s", param.abbr, param.name)
    end
    self.ui.m_nameTxt:setString(nameStr)

    if param.uid == utils.getSelfUid() then
        self.ui.m_nameTxt:setColor(cc.c3b(255, 203, 0))
        self.ui.m_powerTxt:setColor(cc.c3b(255, 203, 0))
    else
        self.ui.m_nameTxt:setColor(cc.c3b(193, 226, 231))
        self.ui.m_powerTxt:setColor(cc.c3b(193, 226, 231))
    end
    local info_pic      = param.pic or ""
    local info_picVer   = tonumber(param.picVer)
    local info_uid      = param.uid or ""
    local info_picfraId = param.picfraId or ""
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 85)
    self.ui.m_icon:removeAllChildren()
    self.ui.m_icon:addChild(headIcon)

    local rankIcon = "Alliance_R" .. param.rank .. ".png"
	self.ui.m_rankSpr:setSpriteFrame(CCLoadSprite:call("loadResource", rankIcon))
    if atoi(param.commandTeamId) > 0 then
        self.ui.m_sprTeam:setVisible(self.isFight == 1 or self.isFight == 2)
        self.ui.m_sprTeam:setSpriteFrame(self.dbs10Ctrl:getCommandTeamBgById(param.commandTeamId))
        self.ui.m_lblTeamNum:setString(param.commandTeamId)
    else
        self.ui.m_sprTeam:setVisible(false)
    end

    if atoi(param.commandTroopType) > 0 then
        self.ui.m_sprRole:setVisible(true)
        self.ui.m_nodeRole:setVisible(false)
        self.ui.m_sprRole:setSpriteFrame(self.dbs10Ctrl:getCommandRoleBgById(param.commandTroopType))
    else
        self.ui.m_sprRole:setVisible(false)
        self.ui.m_nodeRole:setVisible(true)
    end

    self.ui.m_tipTxt:setString("")
    self.ui.m_sprBgBattle:setVisible(true)
    if self.isFight == 0 then
        self.ui.m_btnChooseBattle:setVisible(true)
        self.ui.m_btnCancelBattle:setVisible(false)
        self.ui.m_sprYesBattle:setVisible(false)
    elseif self.isFight == 1 then
        self.ui.m_btnChooseBattle:setVisible(false)
        self.ui.m_btnCancelBattle:setVisible(true)
        self.ui.m_sprYesBattle:setVisible(true)
    elseif self.isFight == 2 then
        self.ui.m_btnChooseBattle:setVisible(false)
        self.ui.m_btnCancelBattle:setVisible(false)
        self.ui.m_sprYesBattle:setVisible(false)
        self.ui.m_sprBgBattle:setVisible(false)

        self.ui.m_tipTxt:setString(getLang("140080"))
        
    elseif self.isFight == 3 then
        self.ui.m_btnChooseBattle:setVisible(false)
        self.ui.m_btnCancelBattle:setVisible(false)
        self.ui.m_sprYesBattle:setVisible(false)
        self.ui.m_sprBgBattle:setVisible(false)

        self.ui.m_tipTxt:setString(getLang("52511232", canOpDays))
    elseif self.isFight == 4 then
        self.ui.m_btnChooseBattle:setVisible(false)
        self.ui.m_btnCancelBattle:setVisible(false)
        self.ui.m_sprYesBattle:setVisible(false)
        self.ui.m_sprBgBattle:setVisible(false)

        self.ui.m_tipTxt:setString(getLang("52511231", matchNum))
    else
        self.ui.m_btnChooseBattle:setVisible(false)
        self.ui.m_btnCancelBattle:setVisible(false)
        self.ui.m_sprYesBattle:setVisible(false)
        self.ui.m_tipTxt:setString(getLang("140079"))
    end
end

function DragonBattleMemberCellNew:onEnter()
    gNotifierCenter:listen("MsgDragonBattleS10SetTroop", self.clearTableNode, self)
end

function DragonBattleMemberCellNew:onExit()
    gNotifierCenter:ignoreScope(self)
end

function DragonBattleMemberCellNew:onClickChooseBattle()
    if self.dbs10Ctrl.isFightNumToMax then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("140141"), 3, 0, true)
    else
        if not string.isNilOrEmpty(self.param.uid) then
            self:sendCmdOpBattle(1)
        end
    end
end

function DragonBattleMemberCellNew:onClickCancelBattle()
    if not string.isNilOrEmpty(self.param.uid) then
        self:sendCmdOpBattle(0)
    end
end

function DragonBattleMemberCellNew:sendCmdOpBattle(state)
    local rank = self.dbs10Ctrl:getSelfAllianceRank()
    if rank < 4 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146002"), 3, 0, true)
        return 
    end
    local rp= {
		{"uid",CCString:create(self.param.uid)},
        {"state",CCInteger:create(state)},
        {"playoff",CCBool:create(self.isPlayoff)},
	}
    utils.requestServer('dragon.battle.alliance.play', rp, nil, function ( tbl )
        -- dump( tbl, 'dragon.battle.alliance.play,,,' , 10)
        self.dbs10Ctrl:reqTeamMember()
    end )
end

function DragonBattleMemberCellNew:onTouchBegan(x, y)
    self.m_isMove = false
    self.m_touchPos = ccp(x, y)
    if touchInside(self.ui.m_sprMore, x, y) then
        if self.param.uid == utils.getSelfUid() then
            local curView = PopupViewController:call("getCurrentPopupView")
            if curView and not self.m_tableNode then
                local data = {}
                for k=1, 5 do
                    table.insert(data, {
                        pic=self.dbs10Ctrl:getCommandRoleBgById(k), 
                        index=k, 
                        des=k, 
                        type=self.CellType.ChooseTroop,
                        curTroop=self.param.commandTroopType})
                end
                local params = {
                    type = self.CellType.ChooseTroop,
                    data = data,
                }

                self.m_tableNode = Drequire("game.dragonBattle.S10.command.DragonBattleTeamChooseTable"):create(params)
                curView:addChild(self.m_tableNode)
                local newPos = curView:convertToNodeSpace(cc.p(400, y))
                self.m_tableNode:setPosition(newPos)
                self.m_tableNode:setVisible(true)
            end
            return true
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525376"), 3, 0, true)
        end
    else
        self:clearTableNode()
    end
    return false
end

function DragonBattleMemberCellNew:clearTableNode()
    if self.m_tableNode then
        self.m_tableNode:removeFromParent()
        self.m_tableNode=nil 
    end
end

function DragonBattleMemberCellNew:onTouchMoved(x, y)
    
end

function DragonBattleMemberCellNew:onTouchEnded(x, y)

end

return DragonBattleMemberCellNew