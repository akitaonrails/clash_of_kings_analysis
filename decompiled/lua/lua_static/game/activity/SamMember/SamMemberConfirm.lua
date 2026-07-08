-- @Author:fenghaibin 
-- @Date: 2021-09-29
-- @Description: 山姆会员活动 确认框

local SamMemberConfirm = class("SamMemberConfirm", PopupBaseView)

function SamMemberConfirm:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"SamMemberConfirm.ccbi",0,nil,true,
    {"onClickClose",'onClickCancel','onUseClick'})
	self:initView(params)
end

function SamMemberConfirm:initView(params)
    self:registerTouchFuncs()

    self.m_params = params
    self.m_itemId = params.rewardData.value.id
    self.m_itemNum = params.rewardData.value.num
    self.m_currType = params.currType
    self.m_currItem = params.currItem
    local currComp = utils.getExtendClass( "currencyComponent" ):create(nil,params.currType,params.payItem)
    local picFrame = utils.getSafeSpriteFrame( currComp:getIcon(), "blankFrame.png" )
    if picFrame then
        self.ui.m_coinSpr:setSpriteFrame(picFrame)
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang("9900241"))
    self.ui.m_infoLabel:setString(getLang("104919"))

    local description = luaXmlController:getPropByIdGroup("goods", self.m_itemId, "description")
    local name = luaXmlController:getPropByIdGroup("goods", self.m_itemId, "name")
    self.ui.m_titleLabel:setString(getLang(description))
    self.ui.m_lblTitle:setString(getLang(name))

    self.ui.m_origonCostNum:setString(CC_ITOA_K(tonumber(params.originalCost)))
    self.ui.m_costNum:setString(CC_ITOA_K(tonumber(params.costNum)))

    LibaoCommonFunc.createRewardItemInfo(params.rewardData, self.ui.m_iconNode, 125, 
    nil, self.ui.m_numTxt, nil, true)
end

function SamMemberConfirm:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function SamMemberConfirm:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function SamMemberConfirm:onTouchMoved(x, y)
    self.touchedInView = false
end

function SamMemberConfirm:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onClickClose()
    end
end

function SamMemberConfirm:onClickCancel()
    self:onClickClose()
end

function SamMemberConfirm:onUseClick()
    if self.m_params.callback then
        self.m_params.callback()
    end
    self:onClickClose()
end

return SamMemberConfirm