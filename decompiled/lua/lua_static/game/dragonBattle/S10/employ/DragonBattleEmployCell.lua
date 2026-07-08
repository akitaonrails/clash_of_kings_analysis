-- 巨龙S10 雇佣cell
local DragonBattleEmployCell = class("DragonBattleEmployCell",
    function()
        return cc.Layer:create()
    end
)

local CellStatus = {
    Lock = 0,
    UnLock = 1,
    Invite = 2,
    Pass = 3,
    Fight = 4,
}

function DragonBattleEmployCell:create(param)
    local view = DragonBattleEmployCell.new()
    Drequire("game.dragonBattle.S10.employ.DragonBattleEmployCell_ui"):create(view, 1)
    if view:initNode(param) then
        return view
    end
end

function DragonBattleEmployCell:initNode(param)
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    self.hasAuthor = self.dbs10Ctrl:employAuthority()
    self.unlockItem = self.dbs10Ctrl.unlockEmployItems[atoi(param.pos)]
    self:setData(param)
    return true
end

function DragonBattleEmployCell:setData(param)
    self.param = param
    self.status = atoi(param.status)
    self.pos = atoi(param.pos)
    self.employeeUid = param.employeeUid or ""
    self.userName = ""

    self.ui.m_nodeInvite:setVisible(self.status <= CellStatus.UnLock)
    self.ui.m_nodeInfo:setVisible(self.status >= CellStatus.Invite)
    self.ui.m_sprLock:setVisible(self.status == CellStatus.Lock)
    self.ui.m_btnUnlock:setVisible(self.status == CellStatus.Lock)
    self.ui.m_btnInvite:setVisible(self.status == CellStatus.UnLock)
    self.ui.m_btnFight:setVisible(self.status == CellStatus.Pass)
    self.ui.m_btnUnFight:setVisible(self.status == CellStatus.Fight)
    self.ui.m_btnFight:setEnabled(self.status == CellStatus.Pass)
    self.ui.m_btnUnFight:setEnabled(self.status == CellStatus.Fight)
    self.ui.m_btnClick:setVisible(self.status >= CellStatus.Invite)
    self.ui.m_lblWait:setVisible(self.status == CellStatus.Invite)
    self.ui.m_lblWait:setString(getLang("182008"))

    local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.unlockItem[1]))
    local sf = utils.getSafeSpriteFrame(pic, "blankFrame.png")
    self.ui.m_sprUnlockItem:setSpriteFrame(sf)
    self.ui.m_sprUnlockItem:setScale(30/self.ui.m_sprUnlockItem:getContentSize().width)
    self.ui.m_lblUnlockCost:setString(CC_ITOA_K(atoi(self.unlockItem[2])))

    if param.uinfo then
        local strName = param.uinfo.name
        self.userName = param.uinfo.name
        if string.len(strName) > 10 then
            strName = CCCommonUtilsForLua:call("subStrByUtf8", strName, 0, 10)
            strName = strName .. "..."
        end
        self.ui.m_lblName:setString(strName)
        local kingdomStr = string.format("#%s %s", param.uinfo.sid, param.uinfo.abbr)
        self.ui.m_lblKingdom:setString(kingdomStr)

        local info_pic      = param.uinfo.pic or ""
        local info_picVer   = tonumber(param.uinfo.picVer)
        local info_uid      = param.employeeUid or ""
        local info_picfraId = param.uinfo.picfraId or ""
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 65)
        self.ui.m_nodeHeadPic:removeAllChildren()
        self.ui.m_nodeHeadPic:addChild(headIcon)
    end
end

function DragonBattleEmployCell:onEnter()
    -- body
end

function DragonBattleEmployCell:onExit()
    -- body
end

function DragonBattleEmployCell:onClickUnlock()
    if self.dbs10Ctrl.battleType == 1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000359"), 3, 0, true)
        return
    end
    local toolInfo = ToolController:call("getToolInfoForLua", atoi(self.unlockItem[1]))
	local goodsName = CCCommonUtilsForLua:getPropByIdGroup("goods", self.unlockItem[1], "name")
	local num = toolInfo and toolInfo:call("getCNT") or 0
    local needNum = atoi(self.unlockItem[2])
    if num < needNum then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000353"), 3, 0, true)
    else
        local function confirm()
            self.dbs10Ctrl:reqUnlockEmployee(self.pos)
        end
        YesNoDialog:show(getLang("80000352",getLang(goodsName) .. "x" .. needNum,self.pos), confirm)
    end
end

function DragonBattleEmployCell:onClickInvite()
    if self.hasAuthor then
        local params = {
            pos = self.pos
        }
        local view = Drequire("game.dragonBattle.S10.employ.DragonBattleEmploySearchView"):create(params)
        PopupViewController:addPopupView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137704"), 3, 0, true)
    end
end

function DragonBattleEmployCell:onClickFight()
	if self.hasAuthor then
        if self.dbs10Ctrl.isFightNumToMax then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("150451"), 3, 0, true)
        else
            self.ui.m_btnFight:setEnabled(false)
            self.dbs10Ctrl:reqEmployeeSetOut(self.pos)
        end
        
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137704"), 3, 0, true)
    end
end

function DragonBattleEmployCell:onClickUnFight()
	if self.hasAuthor then
        self.ui.m_btnUnFight:setEnabled(false)
        self.dbs10Ctrl:reqEmployeeSetOut(self.pos, 1)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137704"), 3, 0, true)
    end
end

function DragonBattleEmployCell:onClickClick()
	if self.hasAuthor then
        
        local function confirm()
            self.dbs10Ctrl:reqEmployeeInvite(self.employeeUid, self.pos, 1)
        end
        local str = getLang("623481", self.userName)
        
        YesNoDialog:show(str , confirm)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137704"), 3, 0, true)
    end
end

return DragonBattleEmployCell