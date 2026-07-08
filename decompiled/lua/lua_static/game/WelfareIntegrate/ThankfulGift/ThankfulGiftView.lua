-- @Author:fenghaibin 
-- @Date: 2020-12-01
-- @Description: 感恩有礼主页面
local ThankfulGiftView = class("ThankfulGiftView", function() 
    return cc.Layer:create() 
end)

function ThankfulGiftView:create(viewSize)
	local view = ThankfulGiftView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"ThankfulGiftView.ccbi",0,viewSize,true,
    {'onClickBtnInfo','onBtnBaseLibao','onBtnAccountLibao','onBtnRec2','onBtnRec3','onBtnRec4'
    ,'onBtnRec5','onBtnRec6','onBtnAnonymous','onBtnBaseBox','onBtnUsrBox'})
	if view:initView() then 
    	return view 
    end
end

function ThankfulGiftView:initView()
    local lvTextTbl = {"50030049", "50030050", "50030051", "50030052", "50030053", "50030054"}
    local actId = self:getMgrIns():getActId()
    local lvTextStr = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",actId, "page_text")
    if not string.isNilOrEmpty(lvTextStr) then
        local text_tbl = string.split(lvTextStr, "|")
        for k,v in ipairs(text_tbl) do
            lvTextTbl[k] = v
        end
	end
    self.m_lvTextTbl = lvTextTbl
    self:setMsg(getLang('50030057'))
    self.ui.m_anonymousDes:setString(getLang('50030016'))

    self.ui.m_btnBaseLiabo:setEnabled(false)
    self.ui.m_btnBaseBox:setEnabled(false)
    self.ui.m_btnAccountLibao:setEnabled(false)
    self.ui.m_btnUsrBox:setEnabled(false)
    local isAnonymousOpen = CCCommonUtilsForLua:isFunOpenByKey("thanks_for_gift_anonymous")
    -- local isAnonymousOpen = true
    self.ui.m_bottomNode:setVisible(isAnonymousOpen)
    self.m_isAnonymousOpen = isAnonymousOpen
    for idx=2, 6 do
        local btnName = table.concat({'m_recBtn', idx})
        self.ui[btnName]:setVisible(false)
    end

    self:initClickTime( )
    self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
    self:getMgrIns():reqData()
	return true
end

function ThankfulGiftView:updateView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    self:pushUpdateTipCountMsg()

    if self.m_isAnonymousOpen then
        local isAnonymous = data.isAnonymous
        self.ui.m_selectedIcon:setVisible(isAnonymous == '0')
        self.m_isAnonymous = isAnonymous
    end

    -- 基础礼包
    local baseLibaoId = data.normalGiftId
    local baseLibaoData = LiBaoController.getInstance():getGoldExchangeItemById(baseLibaoId)
    self.m_notBuyBaseLibao = not table.isNilOrEmpty(baseLibaoData)
    self.ui.m_btnBaseLiabo:setEnabled(self.m_notBuyBaseLibao)
    self.ui.m_btnBaseBox:setEnabled(self.m_notBuyBaseLibao)
    local btnBaseStr = self.m_notBuyBaseLibao and getLang('50030055') or getLang('169108') --50030055=感恩礼包
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBaseLiabo, btnBaseStr)
    if not self.m_notBuyBaseLibao then
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName('ThankfulGift_sBox2.png')
        if sf then
            self.ui.m_baseLiaboSpr:setSpriteFrame(sf)
        end
    end
    self.m_baseLibaoData = baseLibaoData

    -- 资格礼包
    local usrTbl = self:getMgrIns():getUeserGiftInfo()
    if table.isNilOrEmpty(usrTbl) then
        self.ui.m_btnAccountLibao:setEnabled(false)
        self.ui.m_btnUsrBox:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAccountLibao, getLang('50030012'))
    else
        local uesrLv = usrTbl[1]
        self.m_uesrLv = uesrLv
        local strLv = self.m_lvTextTbl[atoi(uesrLv)]
        self.ui.m_curUserLv:setString(getLang(strLv))
        local cSize = self.ui.m_curUserLv:getContentSize()
        local picName = table.concat({'ThankfulGift_Lv',uesrLv,'.png'})
        local sf = CCLoadSprite:call("getSF", picName)
        if sf then
            self.ui.m_userLvSpr:setSpriteFrame(sf)
        end
        local uesrLibaoId = usrTbl[2]
        local usrLibaoData = LiBaoController.getInstance():getGoldExchangeItemById(uesrLibaoId)
        if not table.isNilOrEmpty(usrLibaoData) then
            self.ui.m_btnAccountLibao:setEnabled(true)
            self.ui.m_btnUsrBox:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAccountLibao, getLang('50030056')) --50030056=特权礼包
        else
            local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName('ThankfulGift_gBox2.png')
            if sf then
                self.ui.m_usrLiaboSpr:setSpriteFrame(sf)
            end
            self.ui.m_btnAccountLibao:setEnabled(false)
            self.ui.m_btnUsrBox:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAccountLibao, getLang('169108')) --169108=已购买
        end
        self.m_usrLibaoData = usrLibaoData
    end

    local rwdInfoData = self:getMgrIns():getMultipleRwdData()
    self.m_rwdInfoData = rwdInfoData
    if not table.isNilOrEmpty(rwdInfoData) then
        local btnTextTbl = {"50030064", "50030063", "50030065"}
        for k,v in ipairs(rwdInfoData) do
            local idx = tostring(k+1)
            if idx > self.m_uesrLv then
                local btnName = table.concat({'m_recBtn', idx})
                local btnLabelName = table.concat({'m_recBtnTxt', idx})
                local status = v.rewardStatus
                self.ui[btnName]:setVisible(true)
                self.ui[btnName]:setEnabled(status == '3')
                local btnStr = ''
                if status == '3' or (status == '1' and table.isNilOrEmpty(self.m_usrLibaoData)) then
                    local recTextTbl = {"50030058", "50030059", "50030060", "50030061", "50030062"}
                    btnStr = getLang(recTextTbl[k])
                else
                    btnStr = getLang(btnTextTbl[atoi(status)+1])
                end
                self.ui[btnLabelName]:setString(btnStr)
            end
        end
    end
end

function ThankfulGiftView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.ThankfulGift.ThankfulGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ThankfulGiftView:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
end

function ThankfulGiftView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    self:updateTimer()
end

function ThankfulGiftView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function ThankfulGiftView:payFinished()
    self:getMgrIns():reqData()
end

function ThankfulGiftView:onClickBtnInfo()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("50030086")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ThankfulGiftView:onBtnBaseLibao( pSender )
    if table.isNilOrEmpty(self.m_data) 
    or utils.delayClickBtn( pSender, 1 ) then
		return
	end
    self:showLibaoData(self.m_baseLibaoData)
end

function ThankfulGiftView:onBtnAccountLibao( pSender )
    if table.isNilOrEmpty(self.m_data) 
    or utils.delayClickBtn( pSender, 1 ) 
    or self:checkNotBuyFlag() then
		return
    end
    self:showLibaoData(self.m_usrLibaoData)
end

function ThankfulGiftView:onBtnBaseBox( pSender )
    if table.isNilOrEmpty(self.m_data) 
    or utils.delayClickBtn( pSender, 1 ) then
        return
    end
    self:showLibaoData(self.m_baseLibaoData)
end

function ThankfulGiftView:onBtnUsrBox( pSender )
    if table.isNilOrEmpty(self.m_data) 
    or utils.delayClickBtn( pSender, 1 ) 
    or self:checkNotBuyFlag() then
        return
    end
    self:showLibaoData(self.m_usrLibaoData)
end

function ThankfulGiftView:checkNotBuyFlag()
    if self.m_notBuyBaseLibao then
        -- 50030080=购买【感恩礼包】后，将激活【特权礼包】的购买资格。
        CCCommonUtilsForLua:call("flyHint", "", "",getLang('50030080'))
        return true
    end
end

function ThankfulGiftView:showLibaoData(exchangeData)
    if table.isNilOrEmpty(exchangeData) then
        CCCommonUtilsForLua:call("flyHint", "", "",getLang('5600250'))
        return
    end
    local viewClass = Drequire("game.callFriends_v2.inviteLibao.InviteLibaoShowItemView")
    local view = viewClass:create(exchangeData)
    PopupViewController:addPopupView(view)
end

function ThankfulGiftView:onBtnRec2( )
    local multiple = self.m_rwdInfoData[1].multiple
    self:getMgrIns():reqMultipleReward(multiple)
end

function ThankfulGiftView:onBtnRec3( )
    local multiple = self.m_rwdInfoData[2].multiple
    self:getMgrIns():reqMultipleReward(multiple)
end

function ThankfulGiftView:onBtnRec4( )
    local multiple = self.m_rwdInfoData[3].multiple
    self:getMgrIns():reqMultipleReward(multiple)
end

function ThankfulGiftView:onBtnRec5( )
    local multiple = self.m_rwdInfoData[4].multiple
    self:getMgrIns():reqMultipleReward(multiple)
end

function ThankfulGiftView:onBtnRec6( )
    local multiple = self.m_rwdInfoData[5].multiple
    self:getMgrIns():reqMultipleReward(multiple)
end

function ThankfulGiftView:pushUpdateTipCountMsg()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateThankfulGift"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function ThankfulGiftView:initClickTime( )
    local tomorrowtime = GlobalDataCtr.getTomorrowTime()
    cc.UserDefault:getInstance():setIntegerForKey("ThankfulGiftClickedMarkTime", tomorrowtime)
end

function ThankfulGiftView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

function ThankfulGiftView:setMsg( msg )
    self.ui.m_msglabel:setVisible(false)
    self.ui.m_msglabel:setString("")
    local t_lb = self.ui.m_msglabel1
    if not t_lb then
        t_lb = utils.getExtendClass("adaptLabelTTF").create(msg,
            cc.size(275,150),{cc.c3b(184,172,132),16})
        self.ui.m_msglabel1 = t_lb
        local tt = self.ui.m_msglabel

        local tx,ty = tt:getPosition()
        local pa = tt:getParent()
        pa:addChild(t_lb)
        t_lb:setPosition(cc.p(tx + 275 /2,ty))
    else
        t_lb:setString(msg)
    end
end

function ThankfulGiftView:onBtnAnonymous()
    if self.m_isAnonymousOpen then 
        local isAnonymous = self.m_isAnonymous == '0' and '1' or '0'
        self:getMgrIns():reqAnonymous(isAnonymous)
    end
end

return ThankfulGiftView