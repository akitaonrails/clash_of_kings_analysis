local CrownUnlockView = class("CrownUnlockView",
    function()
        return PopupBaseView:create()
    end
)
CrownUnlockView.__index = CrownUnlockView

local CrownSmallCell = Drequire("game.crown.CrownSmallCell")

function CrownUnlockView:create(param)
    local view = CrownUnlockView.new()
    Drequire("game.crown.CrownUnlockView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function CrownUnlockView:initView(param)
    dump(param, "CrownUnlockView:initView+++",10)
    self.param = param
    self:registerTouchFuncs()
    self.ui.m_nameLabel:setString(param.crownName)
    self.crownManager = require("game.crown.CrownManager")
    self.ui.m_unlockBtn:setEnabled(false)

    self.ui.m_nodePic:removeAllChildren()
    local smallCell = CrownSmallCell:create()
    smallCell:refreshCell(param)
    smallCell:setAnchorPoint(0.5,0.5)
    local size = smallCell:getContentSize()
    smallCell:setPosition(-size.width/2, -size.height/2)
    self.ui.m_nodePic:addChild(smallCell)
    return true
end

function CrownUnlockView:updateView()
    local data = self.crownManager.tblUnlockConditions
    self.ui:setTableViewDataSource("m_conTableView", data)
    self.ui.m_unlockBtn:setEnabled(self.crownManager.isCanUnlockReqCrown)
end

function CrownUnlockView:onUnlockClick()
    if not isFunOpenByKey("FreyrShip_new") and tonumber(self.param.crownId) == 30033503 then -- 弗雷的神船
        self:onCloseButtonClick()
        local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create({firstViewKey = "FreyrShip"})
        PopupViewController:addPopupInView(view)
    else
        self.crownManager.unlockCrown(tonumber(self.param.crownId))
        self:onCloseButtonClick()
    end
end 

function CrownUnlockView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function CrownUnlockView:onUpgradeSubClass(dict)
    local tblParams = dictToLuaTable(dict)
    dump(tblParams, "CrownUnlockView:onUpgradeSubClass+++",10)
    self:onCloseButtonClick()
    local dict = CCDictionary:create() 
    dict:setObject(CCInteger:create(tonumber(tblParams.index)), 'crownIndex')
    if self.crownManager.unlockFrom==1 then
        CCSafeNotificationCenter:postNotification("MSG_CrownNew2doNextViewAni",dict)
    else
        CCSafeNotificationCenter:postNotification("MSG_CrownNew2showCrownDetailByIndex",dict)
    end
end

function CrownUnlockView:onEnter()
    registerScriptObserver(self, self.updateView, self.crownManager.msg_getunlockCrownCommand)
    registerScriptObserver(self, self.onUpgradeSubClass, self.crownManager.msg_upgradeSubClass)
    self.crownManager.getUnlockConditions(tonumber(self.param.crownId))
end

function CrownUnlockView:onExit()
    unregisterScriptObserver(self, self.crownManager.msg_getunlockCrownCommand)
    unregisterScriptObserver(self, self.crownManager.msg_upgradeSubClass)
end

function CrownUnlockView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function CrownUnlockView:onTouchMoved(x, y)
    self.touchedInView = false
end

function CrownUnlockView:onTouchEnded(x, y)
    if self.touchedInView and (not touchInside(self.ui.m_sprBg, x, y)) then 
        self:onCloseButtonClick()
    end
end

return CrownUnlockView



