-- PVE选兵种界面
local PVEChooseArmyTypeView = class("PVERoleInfoView",
	function()
		return PopupBaseView:create()
	end
)
PVEChooseArmyTypeView.__index = PVEChooseArmyTypeView
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
function PVEChooseArmyTypeView:create(armyId)
    local view = PVEChooseArmyTypeView.new()
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    Drequire("game.PVE2023.PVERole.PVEChooseArmyTypeView_ui"):create(view, 0)
    if view:initView(armyId) then
        return view
    end
    return false
end

function PVEChooseArmyTypeView:initView(armyId)
    self.originArmyId = armyId
    self:call("setModelLayerOpacity", 0)
    self.cellArr = {}
    local dialogArr = PVEDataCtl:getChooseArmyDes()
    self.des1 = ""
    self.des2 = ""
    self.totalNum = PVEDataCtl:getChooseArmyLevelTotalTimes()
    if dialogArr then
        self.des1 = dialogArr[1]
        self.des2 = dialogArr[2]
    end
    self:addExplainDes()
    
    self:updateView(armyId)
    return true
end

function PVEChooseArmyTypeView:onEnter()
    gNotifierCenter:listen("PVEChooseArmyTypeView:updateView", self.updateArmyId, self)
    gNotifierCenter:listen("PVEChooseArmyTypeView:chooseArmy", self.updateView, self)
end

function PVEChooseArmyTypeView:updateArmyId(armyId)
    self.originArmyId = atoi(armyId)
    self:updateView(armyId)
end

function PVEChooseArmyTypeView:updateView(armyId)
    self.chooseArmyId = atoi(armyId)
    local armyTypeArr = PVEDataCtl:getArmyTypeArr()
    for k=1, 4 do
        if not self.cellArr[k] then
            local cell = Drequire("game.PVE2023.PVERole.PVEChooseArmyTypeCell"):create()
            self.cellArr[k] = cell
            cell:setPosition(PVEMapConst.ARMY_TYPE_POS[k])
            self.ui.m_nodeArmyCell:addChild(cell)
        end
        self.cellArr[k]:refreshCell(atoi(armyTypeArr[k]), atoi(armyId), self.originArmyId)
    end
    local useNum = PVEDataCtl:getChangeSoldierCount()
    self.ui.m_lblTitle3:setString(getLang(self.des2, self.totalNum, useNum, self.totalNum))
    self.ui.m_btnConfirm:setEnabled(self.totalNum > useNum)
end

function PVEChooseArmyTypeView:onClickConfirm()
    if PVEDataCtl:getLevel() < PVEDataCtl:getChooseArmyLevelLimt() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630198", PVEDataCtl:getChooseArmyLevelLimt()))
        return
    end
    if self.originArmyId ~= self.chooseArmyId then
        local confirm = function() 
            PVEDataCtl:setPlayerArmyTypeByCmd(self.chooseArmyId)
        end
        YesNoDialog:show(getLang("52630196"), confirm)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("52630195"))
    end
    
end

function PVEChooseArmyTypeView:onClickBtnClose()
	PopupViewController:call("removePopupView", self)
end

function PVEChooseArmyTypeView:onExit()
    gNotifierCenter:ignoreScope(self)
end

function PVEChooseArmyTypeView:addExplainDes()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerContent:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang(self.des1), "Helvetica", 20, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(85, 62, 31))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

return PVEChooseArmyTypeView
