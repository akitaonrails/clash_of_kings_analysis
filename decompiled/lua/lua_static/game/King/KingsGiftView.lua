local downH =75
local upH =145
local cellPerLine =130
local numPerLine =4
local KingsGiftView =class("KingsGiftView",function()
    return PopupBaseView:create()
end)

function KingsGiftView:create(serverId) --view|void
    local view = KingsGiftView.new()
    if view:initView(serverId) == false then
        return nil
    end
    return view
end

function KingsGiftView:initView(serverId)    
    
    local ccb = CCBLoadFile('ccbi/KingsGiftViewLua.ccbi',self)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    ccb:registerScriptHandler(onNodeEvent)

    self.m_serverId =serverId
    if self:init(true) == false then
        return false
    end

    self:setIsHDPanel(true)

    local winSize = cc.Director:sharedDirector():getIFWinSize()

    CCLoadSprite:call("doResourceByCommonIndex",8, true)
    CCLoadSprite:call("doResourceByCommonIndex",7, true)
    CCLoadSprite:call("doResourceByCommonIndex",310, true)

    self.m_info = {}

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self:setContentSize(winSize) 
    else
        local addH = winSize.height -852
        local size =cc.size(self.m_listContainer:getContentSize().width,self.m_listContainer:getContentSize().height+addH)
        self.m_listContainer:setContentSize(size)
        self.m_bgContainer:setPositionY(self.m_bgContainer:getPositionY() - addH)
        self.m_downNode:setPositionY(self.m_downNode:getPositionY()-addH)
    end


    --创建tableView
    local size = self.m_listContainer:getContentSize()
    self.m_tableView = cc.TableView:create(size)

    local cellSizeForTable = function(tab, idx)
        return self:cellSizeForTable(tab, idx)
    end
    local tableCellAtIndex = function(tab, idx)
        return self:tableCellAtIndex(tab, idx)
    end
    local numberOfCellsInTableView = function(tab)
        return self:numberOfCellsInTableView(tab)
    end

    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)

    self.m_listContainer:addChild(self.m_tableView)

    -- 设置按钮title
    CCCommonUtilsForLua:setButtonTitle(self.m_introBtn, getLang("108730"))
    CCCommonUtilsForLua:setButtonTitle(self.m_historyBtn,getLang("110110"))

    -- 火焰粒子
    require "game.particle.ParticleFireAni"
	local par1 = ParticleFireAni:create()
    self.m_fireNode1:addChild(par1)
    
    local par2 = ParticleFireAni:create()
	self.m_fireNode2:addChild(par2)

    self:addBg()

    self:getData()

	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		--self.m_fireNode1:setPositionY(self.m_fireNode1:getPositionY() + Cocos_iPhoneXBottomSpace)
		--self.m_fireNode2:setPositionY(self.m_fireNode2:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.m_listContainer:setPositionY(self.m_listContainer:getPositionY() + Cocos_iPhoneXBottomSpace) 
		self.m_bgContainer:setPositionY(self.m_bgContainer:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.m_downNode:setPositionY(self.m_downNode:getPositionY() + Cocos_iPhoneXBottomSpace)
	end

    return true
end

function KingsGiftView:onEnter()
    self:setTitleName(getLang("110122")) 
    registerScriptObserver(self, self.getDataBack, "MsgKingsGiftGetInfoCommand")
end

function KingsGiftView:onExit()
    unregisterScriptObserver(self, "MsgKingsGiftGetInfoCommand")
end

function KingsGiftView:addBg()
    local tbg =CCLoadSprite:call("loadResource", "technology_09.png")
    local tBatchNode =CCSpriteBatchNode:createWithTexture(tbg:getTexture())
    self.m_bgContainer:addChild(tBatchNode)
    local winSize = cc.Director:sharedDirector():getIFWinSize()
    local maxHight =winSize.height
    local curHight =0

    while curHight < maxHight do
        local bg =CCLoadSprite:createSprite("technology_09.png")
        bg:setAnchorPoint(ccp(0,0))
        bg:setPosition(ccp(0,curHight))
        if CCCommonUtilsForLua:isIosAndroidPad() then
            bg:setScaleX(2.4)
        end
        curHight = curHight + bg:getContentSize().height
        tBatchNode:addChild(bg)
    end
end



function KingsGiftView:getData()

    local KingsGiftGetInfoCommand = Drequire("game.King.KingsGiftGetInfoCommand")
    local cmd = KingsGiftGetInfoCommand:create(self.m_serverId)
    cmd:send()

end

function KingsGiftView:getDataBack(dict)
    local obj = dictToLuaTable(dict)
    if obj and obj.List then
        for k, v in ipairs(obj.List) do
            local tmp = {}
            tmp.presentId =v.presentId
            tmp.pDialogId =v.pDialogId
            tmp.rewardId =v.rewardId
            tmp.m_reward =v.reward
            tmp.usedCount =v.usedCount
            tmp.totalCount =v.total
            table.insert(self.m_info,tmp)
        end
    end
    
    self:refreshView()
end

function KingsGiftView:refreshView()
    self.m_tableView:reloadData()
end


function KingsGiftView:onIntroClick(pSender, event)
    FaqHelper:call("getInstance"):call("showSingleFAQ", "45226")
end

function KingsGiftView:onHistoryClick(pSender, event)
    local view = Drequire("game.King.GiftGiveHistoryView"):create(self.m_serverId)
    PopupViewController:addPopupView(view)
end

function KingsGiftView:cellSizeForTable(table, idx)
    if CCCommonUtilsForLua:isIosAndroidPad() then
        return 1536,322
    end
    local info =self.m_info[idx + 1]
    local totalH =0
    local total =#info.m_reward
    totalH = totalH + math.ceil(total * 1 / numPerLine) * cellPerLine +downH+upH
    return 640,totalH
end

function KingsGiftView:tableCellAtIndex(table,idx)
    if idx >= #self.m_info then
        return nil
    end
    local cell =table:dequeueCell()
    local info =self.m_info[idx + 1]
    if not cell then
        cell = Drequire("game.King.KingsGiftCell"):create()
    end
    cell:setData(info,self.m_serverId)
    return cell
end

function KingsGiftView:numberOfCellsInTableView(table)
    return #self.m_info
end


function KingsGiftView:tableCellTouched(tab, cell)

end
return KingsGiftView