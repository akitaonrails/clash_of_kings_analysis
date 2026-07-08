local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local ReminderMgrIns = require("game.LiBao.NewLibaoReminder.NewLibaoReminderMgr").getInstance()
-- 首弹界面及右上礼包显示页面
local LibaoCommonPopupView = class("LibaoCommonPopupView",
    function()
        return PopupBaseView:create()
    end
)
LibaoCommonPopupView.__index = LibaoCommonPopupView

local libaoPngHeight = 570
function LibaoCommonPopupView:create(itemData, firstPageId)
	local view = LibaoCommonPopupView.new()
	if view:initView(itemData, firstPageId) == false then
		return nil
	end
  	return view
end

function LibaoCommonPopupView:initView(itemData, firstPageId)
    self.firstPageId = firstPageId
    self:registerTouchFuncs()
    self.m_saveCurCellIndex = nil
    self.beUseTab = false
    self.m_tableViewTag = 1021
    if itemData then
        self.goldItemList = itemData --itemData为{{...},{...}} 参数改为双层嵌套表，参照 BlogCell:onBtnClickGoTo部分代码
    else
        local tabList,oriList = ModifyLibaoMgrInst:getTabShowTypeBySort()
        if oriList then
            self.m_oldOriList = self.m_newOriList
            self.m_newOriList = oriList
        end
        if tabList[1] then
            self.beUseTab = true
            self.goldItemList = tabList[1]
            LiBaoController.getInstance():removeTimeoutNewPopupValue()
            table.sort(self.goldItemList, function(a, b) 
                local newPopupA = LiBaoController.getInstance():getNewPopupValue(a)
                local newPopupB = LiBaoController.getInstance():getNewPopupValue(b)
                if newPopupA == newPopupB then
                    return tonumber(a.id) > tonumber(b.id)
                end
                return newPopupA > newPopupB
            end)
        else
            return false
        end

        self.m_fromFrontPage = true
    end
    if #self.goldItemList == 0 then
        return false
    end

	if self:init(true, 0) == false then
		-- dump("LibaoCommonPopupView init error")
    	return false	
	end

	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	self:setContentSize(getWinSize())
    
    local offest =  0 
    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 100),function() 
        PopupViewController:call("removePopupView", self)
    end)

    if  payNode then 
        offest = 66
    end 
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
    ccbiURL = "ccbi/CommonPopupView.ccbi"
    local CustomUtility = Drequire("Editor.CustomUtility")
    self.isPadScale = 1
    local ccbNode = CustomUtility:LoadUi(ccbiURL, self, self, true,0,cc.size(size.width, size.height - offest))
	if ccbNode == nil then
		-- dump("LibaoCommonPopupView loadccb error")
		return false
	end
    
    

	self.viewSize = self.m_contentNode:getContentSize()
   
	-- 下方的底板
	self:addChild(ccbNode)

    if payNode then 
        local Y = ccbNode:getPositionY()
        ccbNode:setPositionY(Y  -  30)
    end 
    if not LibaoLocalizationController:isFuntionOpen() then
        -- dump("jun yu libao bg localiztion is not open1++++")
    	local wallNode = cc.Node:create()
    	self.m_contentNode:addChild(wallNode)
    	wallNode:setScale(1.2)
    	wallNode:setPosition(cc.p(self.viewSize.width*0.5, self.viewSize.height - libaoPngHeight))
    	addWrapSprite(wallNode, "activity1_wall.png", self.viewSize.height - libaoPngHeight)
    end

	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    loadLuaResource(self.rootPath .. "/resources/LiBaoCommonView.plist")
    -- local frameStr = "dyRes_change_btn.png"
    -- local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(frameStr)
    -- if not frame then
    --     frameStr = "c513_change_btn.png"
    -- end

    local turnNode = cc.Node:create()
    self.m_contentNode:addChild(turnNode, 1)
    turnNode:setPosition(cc.p(0, self.viewSize.height - libaoPngHeight * 0.5))
    self.m_turnNode = turnNode

    local function addTurnBtn(side)
        local turnBtn = cc.ControlButton:create()
        turnBtn:setPreferredSize(cc.size(62, 62))
        turnBtn:setEnabled(true)
        local tmpNode = cc.Node:create()
        turnNode:addChild(tmpNode)
        tmpNode:addChild(turnBtn)
        local touchSacleNode = Drequire("utils.CommonTouchScaleSprite"):create("Common666_ICON_jiantou01.png", "c513_change_btn.png")
        tmpNode:addChild(touchSacleNode)
        if side == 0 then
            -- 左边箭头
            tmpNode:setPosition(cc.p(50, 0))
        else
            -- 右边箭头
            tmpNode:setPosition(cc.p(self.viewSize.width - 50, 0))
            tmpNode:setScaleX(-1)
        end
        -- CCCommonUtilsForLua:call("setButtonSprite", turnBtn, frameStr)
        turnBtn:addHandleOfControlEvent(function(eventName,sender)
            self:touchMoveCell(side)
        end, CCControlEventTouchUpInside)
    end
    addTurnBtn(0)
    addTurnBtn(1)

    local pageNode = cc.Node:create()
    turnNode:addChild(pageNode)
    pageNode:setPosition(cc.p(self.viewSize.width*0.5, 35 - libaoPngHeight*0.5))
    self.m_pageNode = pageNode
    
    self.m_beFirst = LiBaoController.getInstance().firstPaySign
    if false and self.m_beFirst and CCCommonUtilsForLua:isFunOpenByKey("daily_pay_first") then --去掉首冲
        local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
        -- self:addChild(view)
        self.m_contentNode:addChild(view, 2)
        view:setPosition(cc.p(50, self.viewSize.height - 100))
    end


	self:initTableView()
	local itemData = self.goldItemList[1]
	if itemData then
	end
    registerNodeEventHandler(self)
    self.isNeedReinitViewForCoupon = false
    self.isNotUpdateForCouponBufOver = true 
    -- self = tolua.cast(self, "PopupBaseView")
    -- self:call("removeModelLayer")

    if self.m_fromFrontPage then
        self:updateNewLibaoRwdNode()
        ReminderMgrIns:getEvent('resetNewUpdate'):add(self.updateNewLibaoRwdNode,self)
    end
    registerScriptObserver(self, self.reinitView, "GoldExchange.Change.end")
    registerScriptObserver(self, self.reinitView_v1, "GoldExchange.Change.end.v1")
    registerScriptObserver(self, self.afterGetFreeLibao, "GoldExchange.Get.FreeLibao")
    registerScriptObserver(self, self.updateLibaoView, "msg_update_libao_view")
    ModifyLibaoMgrInst:tryListenPayBack()
    return true
end

LiBaoCouponController = Drequire("game.LiBao.LiBaoCouponController")
function LibaoCommonPopupView:removeLiBaoConponButton()
    if self.couponBtnNode then 
        self.couponBtnNode:removeFromParent()
        self.couponBtnNode = nil
    end
end

--添加礼包优惠券按钮
function LibaoCommonPopupView:addLiBaoConponButton()
    -- dump("LibaoCommonPopupView:addLiBaoConponButton+++")
    local function showConponDetails(bshow) --显示优惠券详细信息
        if bshow then 
            local function okButtonClick(params)
                local function confirmFunc()
                    PopupViewController:call("removeLastPopupView")
                    LiBaoCouponController:useCoupon(params.itemId)
                    LiBaoCouponController:pullLiBaoCouponBufData()
                    self.isNeedReinitViewForCoupon = true 
                    self.isNotUpdateForCouponBufOver = true        
                    LiBaoController.getInstance():getExchangeDataRefersh() --刷新礼包
                end
                if params then 
                    local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", params.itemId, "name"))
                    if not nameStr or nameStr == "" then 
                        nameStr = params.name
                    end    
                    local str = getLang("104955", nameStr)
                    YesNoDialog:show(str, confirmFunc)
                end
            end 
            
            local function pullViewData( )
                LiBaoCouponController:pullLiBaoCouponViewData()
            end

            local params = {}
            params.title = getLang("9441094")
            params.buttonTitle = getLang("102137")
            params.okButtonCallbackFunc = okButtonClick
            params.pullViewDataFunc = pullViewData
            local view = Drequire("game.CommonPopup.SelectingView.SelectingView"):create(params)
            if view then 
                view:addUpdateDataMsg(LiBaoCouponGetViewDataBack)
                PopupViewController:addPopupView(view)
            end
        end
    end

    self:removeLiBaoConponButton()
    self.couponBtnNode = cc.Node:create()
    local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
    view:setPosition(cc.p(50, self.viewSize.height - 100))
    view:setShowPopupWhenTouched(false)
    view:setShowInfoCallbackFunc(showConponDetails)
    self.couponBtnNode:addChild(view)
    self.m_contentNode:addChild(self.couponBtnNode, 2)

    local spr = nil
    local frame = CCLoadSprite:call("getSF", "libao_coupon_btn.png")
    if frame ~= nil then 
        spr = CCLoadSprite:call("createSprite","libao_coupon_btn.png")
        spr:setScale(0.5)
        view:showOldBtnIconByNum(2,false)
        view:setNewBtnBgIcon(spr)
    else
        -- dump("error:li bao you hui quan button icon is not found+++")
    end
end

function LibaoCommonPopupView:onLiBaoCouponBufGetDataBack()
    local hasBuf = LiBaoCouponController:hasLiBaoCouponBuf()
    -- dump(hasBuf, "LibaoCommonPopupView:onLiBaoCouponBufGetDataBack+++")
    if hasBuf then 
        self:removeLiBaoConponButton()
    else
        local data = LiBaoCouponController:pullLiBaoCouponViewData()
        if #data > 0 then
            self:addLiBaoConponButton()
        end
    end
end

function LibaoCommonPopupView:onGoldExchangeListChange()
    if self.isNeedReinitViewForCoupon then 
        self:reinitView()
        self.isNeedReinitViewForCoupon = false
    else

    end
end

-- -- 重新初始化礼包界面
-- function LibaoCommonPopupView:reinitView( )
--     dump("LibaoCommonPopupView:reinitView+++")
--     local tabList = LiBaoController.getInstance():getTabShowTypeBySort()
--     if tabList[1] then
--         self.goldItemList = tabList[1]
--         table.sort(self.goldItemList, function(a, b) 
--             return tonumber(a.popup) > tonumber(b.popup)
--         end)

--         local listSize = #(self.goldItemList)
--         if self.m_tableView and self.currentCellIndex and self.currentCell and (self.currentCellIndex <= listSize) then
--             dump(self.currentCellIndex, "refresh cell+++")
--             self.currentCell:refresh({itemData = self.goldItemList[self.currentCellIndex+1], index = self.currentCellIndex})
--         end
--     end
-- end

function LibaoCommonPopupView:onEnter()
	-- dump("LibaoCommonPopupView enter ~~~~~~~~~~~")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 2, false)
    registerScriptObserver(self, self.onLiBaoCouponBufGetDataBack, LiBaoCouponBufGetDataBack)
    -- registerScriptObserver(self, self.reinitView, "GoldExchange.Change.end")
    LiBaoCouponController:pullLiBaoCouponBufData()
    registerScriptObserver(self, self.onGetCallPaymentMsg, "gold_callPayment_notify")
end


function LibaoCommonPopupView:refreshLibao( libaoData,pageIndex )
    -- cclog("refreshLibao .... %s",pageIndex)
    self.goldItemList[pageIndex] = libaoData
    self.m_tableView:reloadData()
    self.m_tableView:moveNextCell(pageIndex - 1,true)
end

function LibaoCommonPopupView:onExit()
	-- dump("LibaoCommonPopupView onExit ~~~~~~~~~~~")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, LiBaoCouponBufGetDataBack)
    -- unregisterScriptObserver(self, "GoldExchange.Change.end")
    unregisterScriptObserver(self, "gold_callPayment_notify")
end

function LibaoCommonPopupView:onCleanup()
    unregisterScriptObserver(self, "GoldExchange.Change.end")
    unregisterScriptObserver(self, "GoldExchange.Change.end.v1")
    unregisterScriptObserver(self, "GoldExchange.Get.FreeLibao")
    unregisterScriptObserver(self, "msg_update_libao_view")
    LiBaoController.getInstance():destoryFactory()

    if self.m_fromFrontPage then
        ReminderMgrIns:getEvent('resetNewUpdate'):remove(self.updateNewLibaoRwdNode,self)
    end
end

function LibaoCommonPopupView:update(dt)
    -- dump("LibaoCommonPopupView:update+++")
	local isCouponBufTimeOver = LiBaoCouponController:isCouponBufTimeOver()
    if isCouponBufTimeOver and self.isNotUpdateForCouponBufOver then
        -- dump("coupon buf time over, need update+++") 
        self.isNotUpdateForCouponBufOver = false
        self.isNeedReinitViewForCoupon = true
        LiBaoController.getInstance():getExchangeDataRefersh() --刷新礼包
    end
end

function LibaoCommonPopupView:onCloseBtnClick(autoClose)
    local closeFun = function ()
        PopupViewController:call("removePopupView", self)
    end
    if self.closeCallBackTag then
        self:closeCallBack(closeFun, autoClose)
    else
        closeFun()
    end
end

-- 礼包关闭额外的逻辑
function LibaoCommonPopupView:setCloseCallBackTag(tag)
    self.closeCallBackTag = tag
end

function LibaoCommonPopupView:closeCallBack(closeFun, autoClose)
    local hasCallBack = false
    local callBackArr = {
        {
            showType = "310",
            callBack = require("game.magic.MagicManager").closeItemGetMethodViewFunction,
            fun = "magic_push",
        }
    }

    if autoClose == true then
        hasCallBack = true
    else
        if #self.goldItemList > 0 then
            for k, v in ipairs(callBackArr) do
                if v.showType == self.goldItemList[1].show_type 
                and CCCommonUtilsForLua:isFunOpenByKey(v.fun) then
                    hasCallBack = true
                    v.callBack(closeFun)
                end
            end
        end
    end
    
    if not hasCallBack then
        closeFun()
    end
end

function LibaoCommonPopupView:updateLibaoView()
    if self.closeCallBackTag then
        local showType = self.goldItemList[1].show_type 
        self.goldItemList = LiBaoController.getInstance():getExchangeListByShowType(showType)
        if #self.goldItemList > 0 then --停留在购买界面，刷新数据
            self:initTableView()
        else
            self:onCloseBtnClick()
        end
    end
end

function LibaoCommonPopupView:tryReCreateTableView( )
    if ModifyLibaoMgrInst:isOpen() then
        if self.m_forceRecreate then
            self.m_forceRecreate = nil
            self.m_contentNode:removeChildByTag(self.m_tableViewTag)
            self.m_tableView = nil
            return
        end

        if not table.isNilOrEmpty( self.m_oldOriList) and 
            not table.isNilOrEmpty( self.m_newOriList) then
            if #self.m_oldOriList ~= #self.m_newOriList then
                self.m_contentNode:removeChildByTag(self.m_tableViewTag)
                self.m_tableView = nil
            end
        end
    end
end

function LibaoCommonPopupView:initTableView()
	if #self.goldItemList > 1 then
		self.m_turnNode:setVisible(true)
	else
		self.m_turnNode:setVisible(false)
	end

	local tbl = self.goldItemList
    local num = #tbl
    if num == 0 then
        num = 1
    end
    local offsetX = 30
    local startX = 0 - (num-1)*0.5*offsetX
    self.m_pageNode:removeAllChildren()
    for i = 1, num do
        local spr = CCLoadSprite:call("createSprite", "Gold_02_gold_new.png")
        self.m_pageNode:addChild(spr)
        spr:setPositionX(startX + offsetX*(i-1))
        spr:setTag(i)
    end
    local spr = CCLoadSprite:call("createSprite", "Gold_01_gold_new.png")
    self.m_pageNode:addChild(spr)
    self.m_pageflag = spr

	if self.m_tableView then
		self.m_tableView:resetListByNumChange(#self.goldItemList)
    else
        local tbl = self.goldItemList
        -- dump(tbl, "LibaoCommonPopupView:initTableView")
        local pageOrder = 0
        if self.firstPageId then
            for k, v in ipairs(tbl) do
                if tostring(self.firstPageId) == tostring(v.id) then
                    pageOrder = k - 1
                    break
                end
            end
        end
        -- self.rewardCellSize = {}
		local listViewSize = self.viewSize
		local viewPath = ModifyLibaoMgrInst:getLibaoViewPath()
        -- "game.LiBao.LibaoCommonView"
		local view = Drequire(viewPath)

	    local function createFunc(index)
            -- dump("LibaoCommonPopupView:initTableView createFunc"..index)
            local retView = view.new():create({
            		showType = 1,
	                viewSize = listViewSize, 
	                itemData = self.goldItemList[index+1],
	                index = index
	                },self)
            return retView
        end

        local function refreshFunc(cell, index)
            -- dump("LibaoCommonPopupView:initTableView refreshFunc"..index)

            cell:refresh({
                itemData = self.goldItemList[index+1],
                index = index
                })
        end

        local function cellMoveEvent(cell, index)
        	self.curMoveIndex = index
            self.touchMoveBtnIndex = nil
            self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(index+1):getPositionX())
        end

        local function cellTouchedEvent(cell, index)
        	if self.showType == 0 then
	            local path = "game.LiBao.LuaGoldExchangeMoreListView"
	            package.loaded[path] = nil
	            local moreView = require(path):create(self.goldItemList[index+1], false)
	            PopupViewController:addPopupView(moreView)
	        end
        end

        self.m_tableView = Drequire("game.utility.TableViewCircle").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellMoveEvent = cellMoveEvent,
            cellTouchedEvent = cellTouchedEvent,
            cellNum     = #self.goldItemList,
            cellSize    = self.viewSize,
        })
        self.m_tableView:setTag(self.m_tableViewTag)

        self.m_contentNode:addChild(self.m_tableView)
        if pageOrder and pageOrder > 0 and pageOrder < #self.goldItemList then
            self.m_tableView:moveNextCell(pageOrder, true)
        end
	end
end

function LibaoCommonPopupView:touchMoveCell(side)
	if self.touchMoveBtnIndex == nil then
        if self.m_tableView then
            self.m_tableView:moveNextCell(self.curMoveIndex - 1 + side * 2)
            self.touchMoveBtnIndex = true
        end
    end
end

function LibaoCommonPopupView:onTouchBegan(x, y)
    return true
end
function LibaoCommonPopupView:onTouchMoved(x, y)
end
function LibaoCommonPopupView:onTouchEnded(x, y)
end

function LibaoCommonPopupView:afterGetFreeLibao(  )
    self.m_forceRecreate = true
    self.m_saveCurCellIndex = self.curMoveIndex or 1
    self:reinitView()
end

function LibaoCommonPopupView:reAdjustPageIndex( lastBuyLibao,lastPageIndex )
    if table.isNilOrEmpty(self.goldItemList) then
        return lastPageIndex
    end

    local pg = lastBuyLibao.priceGroup
    if string.isNilOrEmpty(pg) then
        return lastPageIndex
    end

    local all_len = #self.goldItemList
    for i=0,0xff do
        local ti_arr = i == 0 and {lastPageIndex} or {lastPageIndex - i,lastPageIndex + i}
        local reachEdge = false
        for _,v in ipairs(ti_arr) do
            reachEdge = reachEdge or (v < 1 or v > all_len)
        end

        if reachEdge then
            break
        end
        for _,v in ipairs(ti_arr) do
            local itemData = self.goldItemList[v]
            if not table.isNilOrEmpty(itemData) then
                if pg == itemData.priceGroup then
                    return v
                end
            end
        end
    end

    return lastPageIndex
end

function LibaoCommonPopupView:reinitView_v1( )
    self.m_forceRecreate = true
    self.m_saveCurCellIndex = self.curMoveIndex or 1
    self:reinitView()
    local lastBuyLibao = ModifyLibaoMgrInst:recLastBuyLiabo()
    local lastPageIndex = ModifyLibaoMgrInst:recPayPageIndex()
    if lastBuyLibao and lastPageIndex then
        local cur,max = ModifyLibaoMgrInst:getLiBaoBuyTimes(lastBuyLibao),
                    LiBaoController.getInstance():getLiBaoMaxCount(lastBuyLibao)

        local tbefore = lastPageIndex
        lastPageIndex = self:reAdjustPageIndex(lastBuyLibao,lastPageIndex)
        local need_stay_old_page = true
        repeat
            -- 无限购,买完还停在购买页
            if max < 0 then
                break
            end

            -- 限购,但次数还有,买完还停在购买页
            if cur < max then
                break
            end

            -- 限购,次数用完,但该组还有其它礼包,买完还停在购买页
            local sg = ModifyLibaoMgrInst:getSameGroupData(lastBuyLibao)
            if not table.isNilOrEmpty(sg) then
                lastBuyLibao = sg[1]
                break
            end

            -- 其它情况,买完跳到别的页签
            need_stay_old_page = false
        until true


        if need_stay_old_page then            
            self:refreshLibao(lastBuyLibao,lastPageIndex)
            ModifyLibaoMgrInst:resetPriceGroupIdx()
            ModifyLibaoMgrInst:resetPayPageIndex()
            local tbView = self.m_tableView

            local cell = tbView:cellAtIndex(lastPageIndex - 1)
            if cell and tolua.type(cell,"cc.Node") then
                local idx = ModifyLibaoMgrInst:tellLibaoInGroupIndex(lastBuyLibao)
                if idx then
                    cell:setCurShow(idx)
                end
            end
        end
    end
end

-- 重新初始化礼包界面
function LibaoCommonPopupView:reinitView( )
    if self.m_saveCurCellIndex == nil then
        return
    end
    local tabList,oriList = ModifyLibaoMgrInst:getTabShowTypeBySort()
    if oriList then
        self.m_oldOriList = self.m_newOriList
        self.m_newOriList = oriList
    end

    if tabList[1] then
        self.goldItemList = tabList[1]
    else
        self:onCloseBtnClick(true)
        return
    end

    if self.m_tableView then
        local listSize = #(self.goldItemList)
        LiBaoController.getInstance():removeTimeoutNewPopupValue()
        table.sort(self.goldItemList, function(a, b) 
            local newPopupA = LiBaoController.getInstance():getNewPopupValue(a)
            local newPopupB = LiBaoController.getInstance():getNewPopupValue(b)
            if newPopupA == newPopupB then
                return tonumber(a.id) > tonumber(b.id)
            end
            return newPopupA > newPopupB
        end)

        self:tryReCreateTableView()
        self:initTableView()
        if self.curMoveIndex 
            and self.m_saveCurCellIndex <= listSize
            then
            self.m_tableView:moveNextCell(self.m_saveCurCellIndex, true)
        end
    end
    self.m_saveCurCellIndex = nil

    -- dump("LibaoCommonPopupView:reinitView+++ end!!!!!!!!!!!!!!!!!!!!!1")
end

function LibaoCommonPopupView:onGetCallPaymentMsg()
    -- dump("LibaoCommonPopupView:onGetCallPaymentMsg ~~~~~~~")
    -- 若是获取系统礼包数量，则保留页面，否则关闭本页面
    if self.beUseTab then
        self.m_saveCurCellIndex = self.curMoveIndex
        self.m_goldItemNum = #self.goldItemList
    else
        self:onCloseBtnClick(true)
    end
end

function LibaoCommonPopupView:updateNewLibaoRwdNode()
    if ReminderMgrIns:isOpen() then
        if not self.m_newLibaoBox then
            local boxNode = Drequire("game.LiBao.NewLibaoReminder.NewLibaoReminderNode").create()
            self.m_newLibaoRwdNode:addChild(boxNode)
            self.m_newLibaoBox = boxNode
        end
        if not self.m_newLibaoBanners and CCLoadSprite:call("loadDynamicResourceByName", "NewLibaoReminder_face") then
            local curLanguage = LocalController:call("getLanguageFileName")
            local sprName = curLanguage == "zh_CN" and 'NewLibaoReminder_ch.png' or 'NewLibaoReminder_en.png'
            local spr = CCLoadSprite:createSprite(sprName)
            self.m_newLibaoRemNode:addChild(spr)
            spr:setVisible(false)
            self.m_newLibaoBanners = spr
        end
        self.m_newLibaoRwdNode:setVisible(ReminderMgrIns:isCanGetFreeRwd())
        if ReminderMgrIns:checkNewUpdateLibao() then
            ReminderMgrIns:resetNewUpdateLibao()
            self:runBannersAnimation( )
        end
    end
end

function LibaoCommonPopupView:runBannersAnimation( )
    local banners = self.m_newLibaoBanners
    local function callback()
        banners:setVisible(false)
    end 
    if banners then
        banners:setVisible(true)
        banners:setOpacity(0)
        local fadeIn = cc.FadeIn:create(0.2)
        local delT = cc.DelayTime:create(2)
        -- local blink = cc.Blink:create(0.8, 3)
        local fadeOut = cc.FadeOut:create(1)
        local func = cc.CallFunc:create(callback)
        banners:runAction(cc.Sequence:create(fadeIn, delT, fadeOut, func))
    end
end

return LibaoCommonPopupView

