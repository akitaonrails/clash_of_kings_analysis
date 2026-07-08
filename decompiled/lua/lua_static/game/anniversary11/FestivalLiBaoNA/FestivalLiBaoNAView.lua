-- 周年庆节日礼包新兵种
local FestivalLiBaoNAView = class("FestivalLiBaoNAView", cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()

function FestivalLiBaoNAView:create(id, viewSize) 
    local view = FestivalLiBaoNAView.new()
    Drequire("game.anniversary11.FestivalLiBaoNA.FestivalLiBaoNAView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function FestivalLiBaoNAView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NAPack_face")
    self.positionYInMainView = 75
    self.ctrl = require("game.anniversary11.FestivalLiBaoNA.FestivalLiBaoNAController").getInstance()
    self.actObj = ActivityController:call("getActObj", tostring(id))
	if not self.actObj then return end
    self.v_endTime = atoi(self.ctrl.m_endTime)/1000

    self.canReward = false
    self.rewardTime = 0
    self.m_rewardData = {}
    self:refreshTab()
    self.curSelId = -1
    
    ModifyLibaoMgrInst:tryListenPayBack()
    return true
end

function FestivalLiBaoNAView:refreshTab()
    self.tabList = self:getGiftListSort()
    if #self.tabList <= 1 then
        self:changeTabSelect(self.tabList[1],true)
        self.ui.m_lineSpr:setVisible(false)
        return
    end
    self:createArcTB()
end

-- 弧形列表
function FestivalLiBaoNAView:createArcTB()
    self.ui.m_nodeItems:removeAllChildren()
    self.arcTB = nil
    if not self.arcTB then
        local viewSize = self.ui.m_nodeItems:getContentSize()
        local callback = function (id,isTouch)
            self.curSelId = id
            self:changeTabSelect(self.curSelId, true)
        end
        self.arcTB = Drequire("game.anniversary11.FestivalLiBaoNA.FestivalLiBaoScrollView"):create(viewSize,self.tabList,callback)
        self.ui.m_nodeItems:addChild(self.arcTB)
    end
end

function FestivalLiBaoNAView:getGiftListSort()
    local _availableGifts = self.ctrl:getGiftList()
    if #_availableGifts <= 1 then
        return _availableGifts
    end

    if #_availableGifts == 2 then
        local temp = {}
        table.append(temp, _availableGifts)
        table.append(temp, _availableGifts)
        _availableGifts = temp
    end

    local tempLen =  #_availableGifts%2 ==0 and #_availableGifts - 1 or  #_availableGifts
    local midIndex = math.floor(tempLen/2)
    -- 右移n位
    local shift = #_availableGifts < 3 and 0 or midIndex
    if shift > 0 then
        local newTable = {}
        local len = #_availableGifts
        for i = 1, len do
            local newPos = i + shift
            if newPos > len then
                newPos = newPos - len
            end
            newTable[newPos] = _availableGifts[i]
        end
        _availableGifts = newTable
    end
    
    return _availableGifts
end

function FestivalLiBaoNAView:changeTabSelect(giftId, isForce)
    if self.curSelId == giftId and not isForce then
        return
    end
    self.curSelId = giftId

    local itemData = self.ctrl:getGiftDataById(giftId)
    self.v_giftInfo = itemData
    if table.isNilOrEmpty(itemData) then return end

    local p_arr = string.splitNSep(itemData.item, "|;")
    table.reverse(p_arr)
    local itemBlingNum = 0
    if itemData.para3 then 
        itemBlingNum = tonumber(itemData.para3) 
    end
    local itemsData = {}
    for k,v in ipairs(p_arr) do
        local isItemBling = false
        if itemBlingNum and k <= itemBlingNum then 
            isItemBling = true
        end
        local data = {type = 0, itemId = v[1], num = v[2] or "1"}
        table.insert(itemsData,data)
    end
    self.m_rewardData = itemsData
    if not self.m_tableView then
		self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
	end
    self.m_tableView:reloadData()
    
    self.ui.m_lbSubTitle:setString(getLang(itemData.name))
    -- 显示折扣比率
    self.ui.m_percentLabel:setString(itemData.percent.."%")
    -- 支付价格
    local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, newPrice)
    self:refreshLimitBuy(itemData)
end

function FestivalLiBaoNAView:refreshLimitBuy(itemData)
    local cur,max = ModifyLibaoMgrInst:getLiBaoBuyTimes(itemData),
                    LiBaoController.getInstance():getLiBaoMaxCount(itemData)

    local noLimit = max == -1
    local strTxt = noLimit and getLang("350318") or string.format("%s %s/%s",getLang("350317"),cur,max)
    self.ui.m_lbLimit:setString(strTxt)
end

function FestivalLiBaoNAView:refreshView()
    local data = self.ctrl:getInfo()
    self.v_endTime = atoi(self.ctrl.m_endTime)/1000
    self.canReward = data.canReward == "1"
    self.rewardTime = data.rewardTime
    self.ui.m_rewardBtn:setEnabled(self.canReward)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_rewardSpr, not self.canReward)

    if self.m_floatAct and not self.canReward then
        self.ui.m_rewardSpr:stopAction(self.m_floatAct)
    end
    if self.canReward then
        self.m_floatAct = self.ui.m_rewardSpr:runAction(self:playShake(0.1, 5))
    end
end

function FestivalLiBaoNAView:updateActityTime()
    -- 剩余时间
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function FestivalLiBaoNAView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("671104")..format_time(_time))

        if self.rewardTime then
            local _rewardTime = atoi(self.rewardTime)/1000 - _stamp
            local str = _rewardTime>=0 and format_time(_rewardTime - _stamp) or getLang("133251")
            self.ui.m_lbTime:setString(str)
        end
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function FestivalLiBaoNAView:onPaymentBack(ref)
    local _giftList = self.ctrl:getGiftList()
    if #_giftList ~= #self.tabList then
        self:refreshTab()
        return
    end

    local id = ref and ref:getCString()
    if id == self.v_giftInfo.id then
        self:changeTabSelect(self.curSelId, true)
    end
end

function FestivalLiBaoNAView:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_rewardBtn:setEnabled(false)
    self.ctrl:reqGetReward()
end

-- 点击购买
function FestivalLiBaoNAView:onClickBtnBuy( )
    if self.v_giftInfo == nil then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    LiBaoController.getInstance():callPayment(self.v_giftInfo.id)
end

function FestivalLiBaoNAView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(self.ctrl:getActDesc())
    PopupViewController:addPopupView(view)
end

function FestivalLiBaoNAView:onEnter()
    self.ctrl:reqData()
    self:updateActityTime()
    registerScriptObserver(self, self.refreshView, 'MSG_FESTIVALMAINNA_DATA')
    registerScriptObserver(self, self.refreshView, 'MSG_FESTIVALMAINNA_REWARD')
    registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.onPaymentBack, GOLDEXCHANGE_LIST_CHANGE)
end

function FestivalLiBaoNAView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self,  "MSG_FESTIVALMAINNA_DATA")
    unregisterScriptObserver(self,  "MSG_FESTIVALMAINNA_REWARD")
    unregisterScriptObserver(self,  PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self,  GOLDEXCHANGE_LIST_CHANGE)
end

function FestivalLiBaoNAView:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx>#self.m_rewardData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = self:createItemNode(self.m_rewardData[dataIdx])
    else
        self:refreshItemNode(cell, self.m_rewardData[dataIdx])
	end
	return cell
end

function FestivalLiBaoNAView:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_rewardData/5)
end

function FestivalLiBaoNAView:numberOfGridsInCell(tab)
	return 5
end

function FestivalLiBaoNAView:gridSizeForTable(tab, idx)
	return 110, 110
end

local iconCellWidth = 90
function FestivalLiBaoNAView:createItemNode(reward)
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(30+nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(30+nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)
    local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    bg:setContentSize(cc.size(100, 24))
    bg:setPositionY(14-nodeSize.width*0.5)
    bg:setPosition(cc.p(30+nodeSize.width*0.5,15))
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(20+iconCellWidth, 15))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth*0.85, nil, numLabel, nil, true)
    return baseNode
end

function FestivalLiBaoNAView:refreshItemNode(node, reward)
    local iconNode = node:getChildByTag(2)
    local numLabel = node:getChildByTag(4)
    LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth*0.85, nil, numLabel, nil, true)
end

function FestivalLiBaoNAView:playShake(sdt, dtShake)
    local dely = cc.DelayTime:create(dtShake)
    local ro1 = cc.RotateTo:create(sdt, -10)
    local ro2 = cc.RotateTo:create(sdt, 10)
    local ro3 = cc.RotateTo:create(sdt, 0)

    local seq = cc.Sequence:create(ro1, ro2, ro3, dely)
    local ani = CCRepeatForever:create(seq)
    return ani
end

return FestivalLiBaoNAView