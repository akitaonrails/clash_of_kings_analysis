--[[ 
	新战报-阵法界面
	2019.10.29	Awen
 ]]
local MailBattleReport2TacticalView = class("MailBattleReport2TacticalView", function() return PopupBaseView:create() end)
local MailManager = require("game.Mail.MailManager").getInstance()

function MailBattleReport2TacticalView.create(data)
    local view = MailBattleReport2TacticalView.new()
    Drequire("game.Mail.MailBattleReport2TacticalView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    if view:initView(data) then
        return view
    end
end
 
function MailBattleReport2TacticalView:initView(data)
    if data and data.aormationId then
        CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
        local _nameId = CCCommonUtilsForLua:call("getPropByIdGroup","Aormation_info",data.aormationId,"name")
        self.ui.m_labelName:setString(getLang(_nameId))

        local _picName1, _picName2
        if data.aormationId == "32111000" then
            _picName1 = "Tactical_left1.png"
            _picName2 = "Tactical_right1.png"
        else
            _picName1 = "Tactical_left2.png"
            _picName2 = "Tactical_right2.png"
        end
        local _picSpr1 = CCLoadSprite:createSprite(_picName1)
        _picSpr1:setScaleX(-0.8)
        _picSpr1:setScaleY(0.8)
        _picSpr1:setAnchorPoint(cc.p(0, 0.5))
        _picSpr1:setPositionY(10)
        self.ui.m_nodeBook:addChild(_picSpr1)

        local _picSpr2 = CCLoadSprite:createSprite(_picName2)
        _picSpr2:setScaleX(-0.8)
        _picSpr2:setScaleY(0.8)
        _picSpr2:setAnchorPoint(cc.p(1, 0.5))
        _picSpr2:setPositionY(10)
        self.ui.m_nodeBook:addChild(_picSpr2)

        local _dataItems = {}
        for i = 1, 8 do
            table.insert(_dataItems, {id = data.aormationId, armyType = i, level = 0, parent = self, finishTime = 0, notClick = true})
        end
        for _,v in ipairs(data.aormationList or {}) do
            local _armyType = atoi(v.armyType)
            for _,vv in ipairs(_dataItems or {}) do
                if _armyType == vv.armyType then
                    vv.level = v.level
                end
            end
        end

        for i,v in ipairs(_dataItems or {}) do
            local tempNode = self.ui["m_node" .. i]
            tempNode:removeAllChildren()
            local node = Drequire("game.TacticalDeploy.TacticalDepUnLockItem"):create(v, viewSize)
            node:setScale(0.8)
            tempNode:addChild(node)
        end
        return true
    end
end

-- 点击关闭
function MailBattleReport2TacticalView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function MailBattleReport2TacticalView:onTouchBegan(x, y)
    if touchInside(self.ui.m_bg, x, y) then
        return false
    end
    return true
end

function MailBattleReport2TacticalView:onTouchMoved(x, y)
end

function MailBattleReport2TacticalView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return MailBattleReport2TacticalView