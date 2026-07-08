--@Description: 怀旧服引导切换界面
--@Author: HanXiaoQiang
--@Date: 2020-03-03 10:47:41
--@LastEditTime: 2020-03-03 10:53:34
--@LastEditors: HanXiaoQiang

local GreenServerAdView = class("GreenServerAdView",PopupBaseView)

function GreenServerAdView:ctor(  )
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"GreenServerAdView.ccbi",0,viewSize,true,{"onClickBtn","onClickBack"})
    self:initView()
end

--非渠道，开放账号系统的正常加载
function GreenServerAdView:initView()
    local isGreen = GlobalDataCtr.checkIsGreenServer()       
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_downBtn, getLang(isGreen and "9711934" or "9711933"))
    local frame = CCLoadSprite:call("getSF", isGreen and "greenServerADSpr_2.png" or "greenServerADSpr_1.png")
    if frame then
        self.ui.m_ADSpr:setSpriteFrame(frame) 
    end
    
    local initType = 1
    local cantChangeAccount = GlobalData:call("shared"):call("cantSwtichAccount")
    if cantChangeAccount and CCCommonUtilsForLua:isFunOpenByKey("cn_bind") then
        local bindSet = GlobalData:call("shared"):getProperty("isChinaPlatFormOpenBindSet")
        if not bindSet then
            initType = 2
        end
    end
    --渠道包，特殊处理标题和提示文本
    if initType == 2 then
        self.ui.m_downBtn:setEnabled(false)
        self.ui.m_titleLabel:setString(getLang(isGreen and "9711953" or "9711955"))
        self.ui.m_labelTip:setString(getLang(isGreen and "9711954" or "9711956"))
    else
        self.ui.m_titleLabel:setString(getLang("9711935"))
        self.ui.m_labelTip:setString(getLang(isGreen and "9711932" or "9711931"))
    end
end

function GreenServerAdView:onEnter()
    
end

function GreenServerAdView:onClickBtn()
    local isAccountBind = GlobalDataCtr.isAccountBind()
	--已绑定
    if isAccountBind then
        PopupViewController:call("removeAllPopupView")
        local view = Drequire("game.deviceAccount.DeviceAccount_v2_View"):create()
		PopupViewController:addPopupInView(view)
    else
        local function confirm()
            PopupViewController:call("removeAllPopupView")
            local view = SetAccountView:call("create")
            PopupViewController:call("addPopupInView", view)
        end
        --E100180=为了您的账户安全，您需要将当前账号绑定后才能开始新游戏。开始新游戏之后，您可通过切换账号功能找回当前账号
        local dia = YesNoDialog:call("show",getLang("E100180"),cc.CallFunc:create(confirm),0,false)
        dia:call("showCancelButton")        
    end
end

function GreenServerAdView:onClickBack()
    self:call("closeSelf")
end

return GreenServerAdView