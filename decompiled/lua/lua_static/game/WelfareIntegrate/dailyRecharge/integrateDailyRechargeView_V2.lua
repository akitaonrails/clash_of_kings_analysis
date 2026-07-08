-- @Author:fenghaibin 
-- @Date: 2019-12-18
-- @Description: 每日好礼V2主页面

local integrateDailyRechargeView_V2 = class("integrateDailyRechargeView_V2", function()
    return cc.Layer:create()
end)

function integrateDailyRechargeView_V2:create(viewSize, ctl)
    local view = integrateDailyRechargeView_V2.new()
    viewSize =  GlobalDataCtr.setViewCokPaymentLayerSize(viewSize, 66)
    Drequire("game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeView_V2_ui"):create(view, 0, viewSize)
    view.ctl = ctl
    if view:initView(viewSize) then
        return view
    end
    return false
end

function integrateDailyRechargeView_V2:initView()
    WelfareIntegrateMainController.isIntegrateDailyRechargeClicked = true
    cc.UserDefault:getInstance():setIntegerForKey("IntegrateDailyRechargeClickedTime", getWorldTime())
    self.ui.m_bottomNode:setVisible(false)


    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_canBuyNode ,hideNodeName = "m_canBuyNode",parent = self.ui})

    if CCCommonUtilsForLua:isFunOpenByKey("every_day_exchange_onekey_buy") then
        self.ui.m_ConditonLabel:setString( getLang("351036"))  --351036=购买下列任意三种礼包后可领取
        self.ui.m_touchBtn:setSwallowsTouches(true)
        self:initAnimAndParNode( )
    else
        self.ui.m_ConditonLabel:setString( getLang("350456"))  --350456=购买完前三档每日礼包后可领取
    end
    local tv = tolua.cast(self.ui.m_listTableView, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_FOR_INDEX)
    tv:registerScriptHandler(function(tab, idx) 
        return self:tableCellAtIndex(view, idx) end, 
        cc.TABLECELL_SIZE_AT_INDEX)  
    tv:registerScriptHandler(function(tab, idx) 
        return self:libaoTblCellSizeForTable(view, idx) end, 
        cc.TABLECELL_SIZE_FOR_INDEX)  

    self.ui.m_ConditonLabel:setVisible( false )
    self.ctl:reqData()

    self.ui.m_tipsLbl:setString(getLang("350454"))  -- 350454=每日回馈好礼
    return true
end

--特殊特效动画在这里添加
function integrateDailyRechargeView_V2:initAnimAndParNode( )
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "skinparticle/DailyRechargeV2_face.json"
    local atlas = rootPath .. "sk_DailyRechargeV2_face.atlas"
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if self.animationObj then
            self.ui.m_animNode:removeAllChildren()
            self.ui.m_animNode:addChild(self.animationObj)
            self.animationObj:setAnimation(0, "animation", true)
        end
    end
end

function integrateDailyRechargeView_V2:libaoTblCellSizeForTable(tab, idx)
    local index = idx + 1
    local width, height = 640, 120
    local rwdData = self.exchangeList[index]
    if not table.isNilOrEmpty( rwdData ) and not string.isNilOrEmpty(rwdData.item) then
        local p_arr = string.splitNSep( rwdData.item, "|;" )
        local rewardNum = p_arr and #p_arr or 0
        local raw_num = math.ceil( rewardNum / 5 - 1 )
        raw_num = raw_num > 0 and raw_num or 0
        height = height + 80 * raw_num
    else
        return 640, 200
    end
    return width, height
end

function integrateDailyRechargeView_V2:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local rwdData = self.exchangeList[index]
    local width, height = self:libaoTblCellSizeForTable(tab, idx)
    local cellClass = Drequire("game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeCell_V2")
    local cell = cellClass:create(idx,{width=width, height=height})
    cell:refreshCell(rwdData, idx)
    return cell
end

function integrateDailyRechargeView_V2:parseData()
    self.exchangeList = self.ctl:processData()
    self.alreadyBuySomeone = self.ctl:getIsAlreadyBuySomeone()
    self.isBuyAllCommon = self.ctl:getIsBuyAllCommon()
    self.isFreeRewarded = self.ctl:getIsFreeRewarded()
    self.isPayRewarded = self.ctl:getIsPayRewarded()
end

function integrateDailyRechargeView_V2:refreshRwdTableView()
    self:pushUpdateTipCountMsg()
    local tblRwdList = {}
    self.ui.m_getTipBG:setVisible( false )
    if self.isFreeRewarded == "1" then
        self.ui.m_btnGetReward:setEnabled( false )
        if self.isPayRewarded == "0" then
            self.ui.m_ConditonLabel:setVisible( true )
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("4200009",""))  --4200009=需解锁{0}
        else
            self.ui.m_ConditonLabel:setVisible( false )
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("9200713")) --9200713=已发放
        end

        --添加界面效果以及动画
        self.ui.m_ParticleNode:removeAllChildren()
        local plistPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
        local particle = ParticleController:call("createParticleForLua", plistPath .. "meirilibaoyouhua_lizi2.plist")
        self.ui.m_ParticleNode:addChild(particle)
        tblRwdList = self.ctl:getPayReward()
    else
        self.ui.m_getTipBG:setVisible( true )
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("101313")) 
        tblRwdList = self.ctl:getFreeReward()
    end
    if tblRwdList and tblRwdList.data then
        for k,v in ipairs(tblRwdList.data) do
            v.isShowFree = self.isFreeRewarded
        end
        self.ui:setTableViewDataSource("m_listTableViewRwd", tblRwdList.data)
    end
end

function integrateDailyRechargeView_V2:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateDailyRecharge"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function integrateDailyRechargeView_V2:refreshView()
    local buyAllExchangeData = self.ctl:getBuyAllExchangeData()
    self.m_buyAllExchangeData = buyAllExchangeData
    if CCCommonUtilsForLua:isFunOpenByKey("every_day_exchange_onekey_buy") 
        and not self.alreadyBuySomeone 
        and not table.isNilOrEmpty(buyAllExchangeData) then
        self.ui.m_bottomNode:setVisible(true)
        self.ui.m_btnBuyAll:setEnabled(true)
        self.ui.m_buyAllDesText:setString( getLang("351035",""))  --351035=立即获得全部礼包
        -- 支付价格
        local newPrice = LuaController:call("getDollarString", buyAllExchangeData.dollar, buyAllExchangeData.product_id)
        self.ui.m_newDownPriceLabel:setString(newPrice)
        local oldPrice = LuaController:call("getDollarString", buyAllExchangeData.oldprice, "")
        self.ui.m_oldDownPriceLabel:setString(oldPrice)

        if  self.payButton then 
            local  bullionPrice = math.ceil(tonumber(buyAllExchangeData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 
    else
        self.ui.m_bottomNode:setVisible(false)
        if not self.refreshListTableView then
            self.refreshListTableView = true
            local contentSize = self.ui.m_listNode:getContentSize()
            self.ui.m_listTableView:setViewSize(cc.size(contentSize.width, contentSize.height + 100))
            local pos_y = self.ui.m_listTableView:getPositionY()
            self.ui.m_listTableView:setPositionY(pos_y - 100)
        end
    end

    self.ui.m_pNodePic:removeAllChildren()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local spr,isdefault = getSafeSprite("DailyRechargeBg.png","kingRoad_picBG2.png")
    if isdefault then
        spr:setScale(1.04)
    end
    if spr then
        self.ui.m_pNodePic:addChild(spr)
    end
   
    self.ui.m_nodeBoxIcon:removeAllChildren()

    if CCCommonUtilsForLua:isFunOpenByKey("daily_pay_first") then 
        local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
        if view then 
            view:setInfoNodePos(0, 30)
            local icon = "bigSell_guan.png" 
            if self.alreadyBuySomeone or (not LiBaoController.getInstance().firstPaySign) then 
                icon = "bigSell_kai.png"
                view:setCustomLableInfo(getLang("9200218"))
            end
            local spr = CCLoadSprite:call("createSprite", icon)
            view:showOldBtnIcon(false)
            spr:setScale(0.5)
            view:setNewBtnBgIcon(spr)
            self.ui.m_nodeBoxIcon:addChild(view, 2)
        end
    end 
    self.ui:setTableViewDataSource("m_listTableView", self.exchangeList)
end

function integrateDailyRechargeView_V2:onGroupListChange()
    self.ctl:reqData()
end

function integrateDailyRechargeView_V2:onGetRwdClicked()
    self.ctl:reqFreeReward()
end

function integrateDailyRechargeView_V2:payFinished()
    self.ctl:reqData()
    self.ui.m_nodeBoxIcon:removeAllChildren()

    if  CCCommonUtilsForLua:isFunOpenByKey("daily_pay_first") then 
        local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
        if view then 
            local spr = CCLoadSprite:call("createSprite", "bigSell_kai.png")
            spr:setScale(0.5)
            view:setInfoNodePos(0, 30)
            view:setCustomLableInfo(getLang("9200218"))
            view:showOldBtnIcon(false)
            view:setNewBtnBgIcon(spr)
            self.ui.m_nodeBoxIcon:addChild(view, 2)
        end
    end 
    
end

function integrateDailyRechargeView_V2:refreshRwdData( )
    local duration = 0.5
    local ro1 = cc.RotateTo:create(duration, cc.vec3(100,0,0))
    local function callback()
        local ro2 = cc.RotateTo:create(0, cc.vec3(0,0,0))
        local seq2 = cc.Sequence:create(ro2)

        self.isFreeRewarded = "1"
        self.ctl.exchangeData.freeRewarded = "1"
        self:refreshRwdTableView()

        self.ui.m_tabrewardsNode:runAction(seq2)

        local ctlr = WelfareIntegrateMainController.getCtrlerByKey("integrateDailyRecharge")
        if ctlr and ctlr.postRedCount then
            ctlr:postRedCount()
        end
    end
    local func = cc.CallFunc:create(callback)
    local seq1 = cc.Sequence:create(ro1, func)
    self.ui.m_tabrewardsNode:runAction(seq1)
end

function integrateDailyRechargeView_V2:onRefresh( )
    self:parseData()
    self:refreshView()
    self:refreshRwdTableView()
end

function integrateDailyRechargeView_V2:onEnter()
    registerScriptObserver(self, self.onGroupListChange, GOLDEXCHANGE_GROUP_LIST_CHANGE)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshRwdData, "DailyRechargeFreeReward_refresh")
    registerScriptObserver(self, self.onRefresh, "DailyRechargeView_refresh")
end

function integrateDailyRechargeView_V2:onExit()
    unregisterScriptObserver(self, GOLDEXCHANGE_GROUP_LIST_CHANGE)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "DailyRechargeFreeReward_refresh")
    unregisterScriptObserver(self, "DailyRechargeView_refresh")
end

function integrateDailyRechargeView_V2:onGotoBtn()
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget("7", "66")
end

function integrateDailyRechargeView_V2:onBtnBuyAll(pSender, event)
    if table.isNilOrEmpty(self.m_buyAllExchangeData) then
        return
    end
    self.ui.m_btnBuyAll:setEnabled(false)
    local exchangeId = self.m_buyAllExchangeData.id
	LuaController:call("callPayment", exchangeId)
end

return integrateDailyRechargeView_V2

