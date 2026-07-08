
-- @Author:zhaibin 
-- @Date: 2021-09-17
-- @Description: 自选周卡

local OptionalWeeklyCardView = class("OptionalWeeklyCardView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function OptionalWeeklyCardView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "SpringGiftFestival_face")
    utils.getExtendClass( "Template_ui" ):create(self,"OptionalWeeklyCardView.ccbi",0,nil,true,
    {"onClickBtnFaq", "onClickBtnBuy", "onClickTaggle1", "onClickTaggle2", "onClickTaggle3"})    
    self:initTableView()
	self:initView()    
end



function OptionalWeeklyCardView:initView()
    
    self.m_selectEvent = utils.getEventClass():new()
    self.m_selectEvent:add(self.refreshSelect,self)
    self:getMgrIns():getInitViewEventEvent():add(self.initViewEvent,self)
    self:getMgrIns():getRefreshViewEvent():add(self.refreshView,self)
    self.ui["m_switchLabel1"]:setString(getLang("9461687"))
    self.ui["m_switchLabel2"]:setString(getLang("9461688"))
    self.ui["m_switchLabel3"]:setString(getLang("9461689"))

    local x, y = self.ui.m_BannerTxt:getPosition()
    local txt = getLang("9461713");
    -- local _labelTxt = IFHyperlinkText:call("create", txt, cc.size(640, 0), false, false)
	-- _labelTxt:setAnchorPoint(cc.p(0, 1))
	-- _labelTxt:setPosition(cc.p(x, y))
    -- self.ui.m_BannerTxt:getParent():addChild(_labelTxt)

    self.ui.m_BannerTxt:setString(txt)
	
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    self:getMgrIns():reqData()
    self:initSeletedBoxs()
    return true
end

function OptionalWeeklyCardView:initSeletedBoxs()
    local itemprefab = Drequire("game.activity.OptionalWeeklyCard.OptionalWeekCardBoxPrefab")
    self.m_boxArry = {};
    for k = 1, 5 do
        local itemNode = itemprefab.new(k)
        self.ui["m_item" .. k]:addChild(itemNode)
        itemNode:setPosition(0, 0)
        self.m_boxArry[k] = itemNode        
    end
end


function OptionalWeeklyCardView:initTableView()
	TableViewSmoker:createView(self.ui, "m_pTableView1", "game.activity.OptionalWeeklyCard.OptionalWeekCardItemType1Cell", 2, 3, "OptionalWeekCardItemType1Cell")
	TableViewSmoker:createView(self.ui, "m_pTableView2", "game.activity.OptionalWeeklyCard.OptionalWeekCardItemType2Cell", 2, 3, "OptionalWeekCardItemType2Cell")
	TableViewSmoker:createView(self.ui, "m_pTableView3", "game.activity.OptionalWeeklyCard.OptionalWeekCardItemType2Cell", 2, 3, "OptionalWeekCardItemType2Cell")
end


function OptionalWeeklyCardView:initViewEvent()
    for k = 1, 3 do
        self:setTableViewDataSource("m_pTableView" .. k, {k, k, k})
    end
    self:refreshView()
end


function OptionalWeeklyCardView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end



function OptionalWeeklyCardView:refreshView()
    self:refreshSelectedBoxs()
    self:refreshBuyBtn()
    self:refreshTaggleBtns()
end


function OptionalWeeklyCardView:refreshTaggleBtns()
    local curLibaoIndex = self:getMgrIns():getCurrBuyLibaoIndex()
    for k = 1, 3 do 
        self.ui["m_tag" .. k]:setEnabled(curLibaoIndex ~= k)
        local fontColor = k == curLibaoIndex and cc.c3b(253,255,103) or cc.c3b(147,147,147)
        local labelName = 'm_switchLabel' .. k
        self.ui[labelName]:setColor(fontColor)
        
    end 
    self.ui.m_bg2:setVisible(curLibaoIndex == 1)
    self.ui.m_bg3:setVisible(false)
    if curLibaoIndex == 1 or curLibaoIndex == 2 then
        self.ui.m_bg3:setVisible(true)
    end
    -- self:onShowParticle()
end

function OptionalWeeklyCardView:onClickTaggle1()
    local exchangeId = self:getMgrIns():getCurrentData("exchangeId")   
    -- 已购买
    if exchangeId ~= "" then
        return 
    end    
    self:getMgrIns():setCurrBuyLibaoIndex(1)
    self:getMgrIns():getRefreshViewEvent():emit()
    self:onRefreshBtnParticle(1)
end

function OptionalWeeklyCardView:onClickTaggle2()
    local exchangeId = self:getMgrIns():getCurrentData("exchangeId")   
    -- 已购买
    if exchangeId ~= "" then
        return 
    end   
    self:getMgrIns():setCurrBuyLibaoIndex(2)
    self:getMgrIns():getRefreshViewEvent():emit()
    self:onRefreshBtnParticle(2)
    
end

function OptionalWeeklyCardView:onClickTaggle3()
    local exchangeId = self:getMgrIns():getCurrentData("exchangeId")   
    -- 已购买
    if exchangeId ~= "" then
        return 
    end    
    self:getMgrIns():setCurrBuyLibaoIndex(3)
    self:getMgrIns():getRefreshViewEvent():emit()
    self:onRefreshBtnParticle(3)
end

function OptionalWeeklyCardView:onRefreshBtnParticle(index)
    local params = {}
    params.parNode = self.ui["m_parNode3"]
    params.isClearBeforeAdd = true
    params.tblParticles = {"sp_Extraction_4"}
    params.tblPositions= {cc.p(0,0)}
    local node = createParticles(params)
    node:setScaleX(0.35)
end

-- 刷新已选择的框
function OptionalWeeklyCardView:refreshSelectedBoxs()
    for k = 1, 5 do
        self.m_boxArry[k]:refreshItem()
    end
end

function OptionalWeeklyCardView:refreshBuyBtn()
    local exchangeId = self:getMgrIns():getCurrentData("exchangeId")   
    -- 已购买
    self.ui.m_btnBuy:setEnabled(true)
    if exchangeId ~= "" then
        -- 可以领取
        if self:IsCanGain() then
            local btnStr = getLang('180014') 
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, btnStr)
            
            return
        end
        -- 不可以领取
        self:updateGainTimer()
        return         
    end

    -- 未购买 根据选择道具的数量显示购买礼包
    local exchangeArray = self:getMgrIns():getCurrentData("exchangeArray")
    if table.isNilOrEmpty(exchangeArray) then
        return
    end
    local curLibaoIndex = self:getMgrIns():getCurrBuyLibaoIndex()
    local libaoId = exchangeArray[curLibaoIndex]
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(libaoId)
    local isCanBuy = false
    if table.isNilOrEmpty(itemData) then
        local btnStr =  getLang('5600250')  --5600250=未获取
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, btnStr)
        self.ui.m_btnBuy:setEnabled(false)        
    else
        isCanBuy = true
        self.exchangeData = itemData
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, newPrice)
        self.ui.m_btnBuy:setEnabled(true)
    end
    
end


function OptionalWeeklyCardView:onShowParticle()
    
    local idx =self:getMgrIns():getCurrBuyLibaoIndex()
    local tarNode = self.ui["m_par" .. idx]
    local tarBtn = self.ui["m_tag" .. idx]

    for k = 1, 3 do
        self.ui["m_par" .. idx]:removeAllChildren()
    end

    local rect = tarBtn:getContentSize()
    local tmpStart = "ShowFire_"
    local maxP = rect.width/2
    local zero = cc.p(0,0)
    for i = 1, 5, 1 do
        local particle = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle:setPosVar(cc.p(rect.width/2, 0))
        particle:setPosition(cc.p(0, rect.height/2))
        tarNode:addChild(particle)
        
        local particle1 = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle1:setPosVar(cc.p(rect.width/2, 0))
        particle1:setPosition(cc.p(0, -rect.height/2))
        tarNode:addChild(particle1)
    end
    
    tmpStart = "ShowFireUp_"
    maxP = rect.height/4
    for i = 1, 5, 1 do
        local particle = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle:setPosVar(cc.p(0, rect.height/2))
        particle:setPosition(cc.p(-rect.width/2, 0))
        tarNode:addChild(particle)
        
        local particle1 = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle1:setPosVar(cc.p(0, rect.height/2))
        particle1:setPosition(cc.p(rect.width/2, 0))
        tarNode:addChild(particle1)
    end
end


function OptionalWeeklyCardView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function OptionalWeeklyCardView:refreshSelect(tbl)
    self.selectIdx = tonumber(tbl.index)
end

function OptionalWeeklyCardView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.OptionalWeeklyCard.OptionalWeeklyCardMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function OptionalWeeklyCardView:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.refreshView,self)
    self:getMgrIns():getInitViewEventEvent():remove(self.initViewEvent,self)
end

function OptionalWeeklyCardView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    self:updateTimer()
    local nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "351153"
    end
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang(nameId))
end

function OptionalWeeklyCardView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end

    if self.getRewardId then
        XEvtTimer:cancelTimer(self.getRewardId)
        self.getRewardId = nil
    end
    
    self:getMgrIns():reset()
end

function OptionalWeeklyCardView:payFinished()
    self:getMgrIns():reqData(true)
end

function OptionalWeeklyCardView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461686")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function OptionalWeeklyCardView:updateTimer()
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

function OptionalWeeklyCardView:updateGainTimer()
    if self.getRewardId then
        XEvtTimer:cancelTimer(self.getRewardId)
        self.getRewardId = nil
    end

    local gainTime = self:getMgrIns():getCurrentData("gainTime")
    if  not gainTime then
        return
    end
    gainTime = gainTime / 1000
    -- 140485=领取倒计时:
    self.getRewardId = XEvtTimer:createCounterTimer(gainTime, function(last)
        local strTmp = getLang("180014") or ""
        if last < 0 then
            if self.getRewardId then
                XEvtTimer:cancelTimer(self.getRewardId)
                self.getRewardId = nil
            end       
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, strTmp)
            self.ui.m_btnBuy:setEnabled(true)
            self:getMgrIns():reqData(true)
        else            
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, strTmp .. format_time(last))
            self.ui.m_btnBuy:setEnabled(false)
        end       
   end)
end

function OptionalWeeklyCardView:onClickBtnBuy( pSender)
    if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end

    local exchangeId = self:getMgrIns():getCurrentData("exchangeId")   
    -- 已购买
    if exchangeId ~= "" then
        -- 可以领取
        if self:IsCanGain() then
            local function func(res, param)
                if res["success"] == "1" then
                    self:getMgrIns():getReward(param)
                end
            end
            if self:checkSeltedItems() then
                self:getMgrIns():setWeekCardItems(func)    
            end
            return
        end
        -- 不可以领取
        return         
    end
    if self.exchangeData then
        local libaoId = self.exchangeData.id
        local index = self:getMgrIns():getCurrBuyLibaoIndex()
        if index == 1 or index == 2 then 
            local function confirmFunc()
                LiBaoController.getInstance():callPayment(libaoId)     
            end           
            local title = getLang("107527")
            local txt = getLang("9461714", index + 2)
            -- YesNoDialog:show(txt, confirmFunc)       
            local YesNoDialog2 = Drequire('game.CommonPopup.YesNoDialog2')
            local view = YesNoDialog2.create(title, txt, confirmFunc, {oneBtnOK = true})      	
            PopupViewController:addPopupView(view)
        else
            LiBaoController.getInstance():callPayment(libaoId)    
        end
	end
end

function OptionalWeeklyCardView:IsCanGain()
    return self:getMgrIns():getCurrentData("canGain") == "1"
end


function OptionalWeeklyCardView:checkSeltedItems()
    local result = true
    local localArry = self:getMgrIns():getLocalBoxData(1)
    if table.isNilOrEmpty(localArry) or #localArry < 3 then
        localArry = localArry or {}
        for k = 1, 3 do
            if k > #localArry then
                self.m_boxArry[k]:blinkNode()
            end
        end        
        result = false
    end

    local curLibaoIndex = self:getMgrIns():getCurrBuyLibaoIndex()
    if curLibaoIndex == 2 and self:getMgrIns():getLocalBoxData(2) == nil then
        self.m_boxArry[4]:blinkNode()
        result = false
    end

    if curLibaoIndex == 3 then
        if self:getMgrIns():getLocalBoxData(2) == nil then
            self.m_boxArry[4]:blinkNode()
            result = false
        end
        
        if self:getMgrIns():getLocalBoxData(3) == nil then
            self.m_boxArry[5]:blinkNode()
            result = false
        end
    end
    return result
end


return OptionalWeeklyCardView
