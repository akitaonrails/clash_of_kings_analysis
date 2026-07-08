--新兵起航 礼包页签
-- 复制的  LibaoCommonPopupView 少量修改 
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local NewArmyCtr = require("game.activity.newArmyAct.NewArmyCtr").getInstance()
local NewArmyLibaoNode = class("NewArmyLibaoNode",cc.Node)
NewArmyLibaoNode.__index = NewArmyLibaoNode

local libaoPngHeight = 300
function NewArmyLibaoNode:create(showTypes,size,firstPageId)
	local view = NewArmyLibaoNode.new()
	if view:initView(showTypes, size,firstPageId) == false then
		return nil
	end
  	return view
end
function NewArmyLibaoNode:refreshLibaoInfo()
    local list = LiBaoController.getInstance():getGoldExchangeList()
   
    local r = table.findAll(list or {},function ( cur )
             for i, v in ipairs(self.showTypes) do
                 if v == cur.show_type then
                    return true
                 end
             end
             return false
        end)
  
    self.goldItemList = {}
    if not table.isNilOrEmpty(r) then
        self.goldItemList = ModifyLibaoMgrInst:_mergeGroupData(r)
    end
end

function NewArmyLibaoNode:initView(showTypes,size,firstPageId)
    self.showTypes = showTypes
    self.firstPageId = firstPageId
    self.m_saveCurCellIndex = nil
  
    self.m_tableViewTag = 1021

    self.beUseTab = true
    self:refreshLibaoInfo()
    if table.isNilOrEmpty(self.goldItemList) then
        return false
    end
    LiBaoController.getInstance():removeTimeoutNewPopupValue()
    table.sort(self.goldItemList, function(a, b) 
        local newPopupA = LiBaoController.getInstance():getNewPopupValue(a)
        local newPopupB = LiBaoController.getInstance():getNewPopupValue(b)
        if newPopupA == newPopupB then
            return tonumber(a.id) > tonumber(b.id)
        end
        return newPopupA > newPopupB
    end)
   
    --dump( self.goldItemList,"self.goldItemList-----")
    
    self.viewSize = size or cc.size(640,850)
   

	-- 下方的底板
	
    if not LibaoLocalizationController:isFuntionOpen() then
        -- dump("jun yu libao bg localiztion is not open1++++")
    	local wallNode = cc.Node:create()
    	self:addChild(wallNode)
    	wallNode:setScale(1.2)
    	wallNode:setPosition(cc.p(self.viewSize.width*0.5, self.viewSize.height - libaoPngHeight))
    	addWrapSprite(wallNode, "activity1_wall.png", self.viewSize.height - libaoPngHeight)
    end

	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    loadLuaResource(self.rootPath .. "/resources/LiBaoCommonView.plist")
    local frameStr = "dyRes_change_btn.png"
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(frameStr)
    if not frame then
        frameStr = "c513_change_btn.png"
    end

    local turnNode = cc.Node:create()
    self:addChild(turnNode, 1)
    turnNode:setPosition(cc.p(0, self.viewSize.height - libaoPngHeight * 0.5))
    self.m_turnNode = turnNode

    local function addTurnBtn(side)
        local turnBtn = cc.ControlButton:create()
        turnBtn:setPreferredSize(cc.size(62, 62))
        turnBtn:setEnabled(true)
        local tmpNode = cc.Node:create()
        turnNode:addChild(tmpNode)
        tmpNode:addChild(turnBtn)
        if side == 0 then
            -- 左边箭头
            tmpNode:setPosition(cc.p(50, 0))
        else
            -- 右边箭头
            tmpNode:setPosition(cc.p(self.viewSize.width - 50, 0))
            tmpNode:setScaleX(-1)
        end
        CCCommonUtilsForLua:call("setButtonSprite", turnBtn, frameStr)
        turnBtn:addHandleOfControlEvent(function(eventName,sender)
            self:touchMoveCell(side)
        end, CCControlEventTouchUpInside)
    end
    addTurnBtn(0)
    addTurnBtn(1)

    local pageNode = cc.Node:create()
    turnNode:addChild(pageNode)
    pageNode:setPosition(cc.p(self.viewSize.width*0.5, 30 - libaoPngHeight*0.5))
    self.m_pageNode = pageNode
    
    self.m_beFirst = LiBaoController.getInstance().firstPaySign
    if false and self.m_beFirst and CCCommonUtilsForLua:isFunOpenByKey("daily_pay_first") then --去掉首冲
        local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
        -- self:addChild(view)
        self:addChild(view, 2)
        view:setPosition(cc.p(50, self.viewSize.height - 100))
    end


	self:initTableView()
	self:runLibaoAction()
    registerNodeEventHandler(self)
    self.isNeedReinitViewForCoupon = false
    self.isNotUpdateForCouponBufOver = true 
   

    registerScriptObserver(self, self.reinitView, "GoldExchange.Change.end")
    registerScriptObserver(self, self.reinitView_v1, "GoldExchange.Change.end.v1")
    registerScriptObserver(self, self.afterGetFreeLibao, "GoldExchange.Get.FreeLibao")
    ModifyLibaoMgrInst:tryListenPayBack()
    return true
end


LiBaoCouponController = Drequire("game.LiBao.LiBaoCouponController")
function NewArmyLibaoNode:removeLiBaoConponButton()
    if self.couponBtnNode then 
        self.couponBtnNode:removeFromParent()
        self.couponBtnNode = nil
    end
end

--添加礼包优惠券按钮
function NewArmyLibaoNode:addLiBaoConponButton()
    -- dump("NewArmyLibaoNode:addLiBaoConponButton+++")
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
    self:addChild(self.couponBtnNode, 2)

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

function NewArmyLibaoNode:onLiBaoCouponBufGetDataBack()
    local hasBuf = LiBaoCouponController:hasLiBaoCouponBuf()
    -- dump(hasBuf, "NewArmyLibaoNode:onLiBaoCouponBufGetDataBack+++")
    if hasBuf then 
        self:removeLiBaoConponButton()
    else
        local data = LiBaoCouponController:pullLiBaoCouponViewData()
        if #data > 0 then
            self:addLiBaoConponButton()
        end
    end
end

function NewArmyLibaoNode:onGoldExchangeListChange()
    if self.isNeedReinitViewForCoupon then 
        self:reinitView()
        self.isNeedReinitViewForCoupon = false
    else

    end
end



function NewArmyLibaoNode:onEnter()
	-- dump("NewArmyLibaoNode enter ~~~~~~~~~~~")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 2, false)
    registerScriptObserver(self, self.onLiBaoCouponBufGetDataBack, LiBaoCouponBufGetDataBack)
    -- registerScriptObserver(self, self.reinitView, "GoldExchange.Change.end")
    LiBaoCouponController:pullLiBaoCouponBufData()
    registerScriptObserver(self, self.onGetCallPaymentMsg, "gold_callPayment_notify")
end


function NewArmyLibaoNode:refreshLibao( libaoData,pageIndex )
    -- cclog("refreshLibao .... %s",pageIndex)
    self.goldItemList[pageIndex] = libaoData
    self.m_tableView:reloadData()
    self.m_tableView:moveNextCell(pageIndex - 1,true)
end

function NewArmyLibaoNode:onExit()
	-- dump("NewArmyLibaoNode onExit ~~~~~~~~~~~")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, LiBaoCouponBufGetDataBack)
    -- unregisterScriptObserver(self, "GoldExchange.Change.end")
    unregisterScriptObserver(self, "gold_callPayment_notify")
end

function NewArmyLibaoNode:onCleanup()
    unregisterScriptObserver(self, "GoldExchange.Change.end")
    unregisterScriptObserver(self, "GoldExchange.Change.end.v1")
    unregisterScriptObserver(self, "GoldExchange.Get.FreeLibao")
    LiBaoController.getInstance():destoryFactory()
end

function NewArmyLibaoNode:update(dt)
    -- dump("NewArmyLibaoNode:update+++")
	local isCouponBufTimeOver = LiBaoCouponController:isCouponBufTimeOver()
    if isCouponBufTimeOver and self.isNotUpdateForCouponBufOver then
        -- dump("coupon buf time over, need update+++") 
        self.isNotUpdateForCouponBufOver = false
        self.isNeedReinitViewForCoupon = true
        LiBaoController.getInstance():getExchangeDataRefersh() --刷新礼包
    end
end


function NewArmyLibaoNode:tryReCreateTableView( )
    if ModifyLibaoMgrInst:isOpen() then
        if self.m_forceRecreate then
            self.m_forceRecreate = nil
            self:removeChildByTag(self.m_tableViewTag)
            self.m_tableView = nil
            return
        end
    end
end

function NewArmyLibaoNode:initTableView()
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
        -- dump(tbl, "NewArmyLibaoNode:initTableView")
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
        viewPath = "game.activity.newArmyAct.NewArmyLibaoGroupBuyView"
		local view = Drequire(viewPath)

	    local function createFunc(index)
            -- dump("NewArmyLibaoNode:initTableView createFunc"..index)
            local retView = view.new():create({
            		showType = 1,
	                viewSize = listViewSize, 
	                itemData = self.goldItemList[index+1],
                    index = index,
                    ccbi = "ccbi/Lua_GoldAdCommonCellUpNewArmy.ccbi",
                    adSize = cc.size(640,300),
	                },self)
            return retView
        end

        local function refreshFunc(cell, index)
            -- dump("NewArmyLibaoNode:initTableView refreshFunc"..index)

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

        self:addChild(self.m_tableView)
        if pageOrder and pageOrder > 0 and pageOrder < #self.goldItemList then
            self.m_tableView:moveNextCell(pageOrder, true)
        end
	end
end
function NewArmyLibaoNode:runLibaoAction()
    --播放过了就不播了
    local aniLocalStr =  "isPlayAni".. PlayerInfoController:getUid() 
    local isPlayAni = cc.UserDefault:getInstance():getBoolForKey(aniLocalStr, false)
    if isPlayAni == true then return end
    if table.isNilOrEmpty(self.goldItemList) then
        return 
    end
    local len = #self.goldItemList
    
    local actionList = {}
    for i=1,len do
        local callFunc = cc.CallFunc:create(function ()
            self.m_tableView:moveNextCell(self.curMoveIndex - 1 + 1 * 2)
        end)
        local interval = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", NewArmyCtr.m_actId, "para2")
        interval = interval ~= "" and tonumber(interval) or 2
        local time  = i == 1 and 0 or interval
        local delay = cc.DelayTime:create(time)
        table.insert(actionList,delay)
        table.insert(actionList,callFunc)
    end
    self:stopAllActions()
    self:runAction(cc.Sequence:create(unpack(actionList)))
    cc.UserDefault:getInstance():setBoolForKey(aniLocalStr, true) 
end
function NewArmyLibaoNode:scrollViewDidScroll(tab)
    self:stopAllActions()
end

function NewArmyLibaoNode:touchMoveCell(side)
	if self.touchMoveBtnIndex == nil then
        if self.m_tableView then
            self.m_tableView:moveNextCell(self.curMoveIndex - 1 + side * 2)
            self.touchMoveBtnIndex = true
            self:stopAllActions()
        end
    end
end



function NewArmyLibaoNode:afterGetFreeLibao(  )
    self.m_forceRecreate = true
    self.m_saveCurCellIndex = self.curMoveIndex or 1
    self:reinitView()
end

function NewArmyLibaoNode:reAdjustPageIndex( lastBuyLibao,lastPageIndex )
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

function NewArmyLibaoNode:reinitView_v1( )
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
function NewArmyLibaoNode:reinitView( )
    if self.m_saveCurCellIndex == nil then
        return
    end
    self:refreshLibaoInfo()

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

    -- dump("NewArmyLibaoNode:reinitView+++ end!!!!!!!!!!!!!!!!!!!!!1")
end

function NewArmyLibaoNode:onGetCallPaymentMsg()
    -- dump("NewArmyLibaoNode:onGetCallPaymentMsg ~~~~~~~")
    -- 若是获取系统礼包数量，则保留页面，否则关闭本页面
    if self.beUseTab then
        self.m_saveCurCellIndex = self.curMoveIndex
        self.m_goldItemNum = #self.goldItemList
    else
        --self:onCloseBtnClick()
    end
end

return NewArmyLibaoNode

