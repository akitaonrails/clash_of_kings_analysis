-- 联盟排行榜ui

--派生
local AllianceBossRankView = class("AllianceBossRankView", function (  )
	return PopupBaseView:call("create")
	end)



require("game.allianceBoss.AllianceBossController")

--构造
function AllianceBossRankView:ctor(    )
	self.curGroupId = ""
	self.curSelServer=1 --1 本地 2全服
	self.rankArray=nil
end

--button callback {
function AllianceBossRankView:onLocalButtonClick()
	if self.curSelServer == 1 then
		return
	end

	self.curSelServer=1
	self:setupSelServer()
end

function AllianceBossRankView:onAllButtonClick()
	if self.curSelServer == 2 then
		return
	end
	self.curSelServer=2
	self:setupSelServer()
end

function AllianceBossRankView:setupSelServer()

	if self.curSelServer == 1 then
		self.m_localButton:setColor(cc.c3b(255,255,255))
		self.m_allButton:setColor(cc.c3b(128,128,128))
	else
		self.m_localButton:setColor(cc.c3b(128,128,128))
		self.m_allButton:setColor(cc.c3b(255,255,255))
	end

	self.m_localButton:setEnabled(self.curSelServer == 2)
	self.m_allButton:setEnabled(self.curSelServer == 1)
	self:refresh()
end

--button callback }


--create   .是静态函数？？
function AllianceBossRankView.create( selGroupId )
	MyPrint("XYLUA:",selGroupId)
	local ret = AllianceBossRankView.new( )
	if ret:initView(selGroupId) ~= true then
		ret = nil
	end
	return ret
end


function AllianceBossRankView:createTabViewTop()
	self.m_tableViewTop = cc.TableView:create(self.m_iconListNode:getContentSize())
	self.m_tableViewTop:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableViewTop:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableViewTop:setDelegate()
	self.m_tableViewTop:setAnchorPoint(cc.p(0, 0))
	self.m_tableViewTop:setSwallowsTouches(true)
	self.m_iconListNode:addChild(    self.m_tableViewTop)

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableViewTop:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableViewTop:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableViewTop:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
end

function AllianceBossRankView:createTabViewDown(  )
	-- body

	self.m_tableViewDown = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_tableViewDown:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableViewDown:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableViewDown:setDelegate()
	self.m_tableViewDown:setAnchorPoint(cc.p(0, 0))
	self.m_tableViewDown:setSwallowsTouches(true)
	self.m_listNode:addChild(self.m_tableViewDown)

	local function cellSizeForTableBottom( view, idx )
		return self:cellSizeForTableBottom(view, idx)
	end

	local function tableCellAtIndexBottom( view, idx )
		return self:tableCellAtIndexBottom(view, idx)
	end

	local function numberOfCellsInTableViewBottom( view )
		return self:numberOfCellsInTableViewBottom(view)
	end

	self.m_tableViewDown:registerScriptHandler(cellSizeForTableBottom,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableViewDown:registerScriptHandler(tableCellAtIndexBottom,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableViewDown:registerScriptHandler(numberOfCellsInTableViewBottom,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)



end

--init
function AllianceBossRankView:initView( selGroupId )

    
	AllianceBossController.getInstance():startGetRank()
	self.curGroupId = selGroupId
	MyPrint("XYLUA:initView ",self.curGroupId)
	self:init(true, 0)

	local function onNodeEvent(event)
		if event == "enter" then
				self:onEnter()
		elseif event == "exit" then
					self:onExit()
		end
	end

	self:registerScriptHandler(onNodeEvent)

	self:setHDPanelFlag(true)

	 if CCCommonUtilsForLua:call("isIosAndroidPad") then
	 	local winsize = cc.Director:getInstance():getIFWinSize()
	 	self:setScale(winsize.width/640.0)
	 end
	self.groupData = AllianceBossController.getInstance():getAllBossGroupIds()

	local winsize = cc.Director:getInstance():getIFWinSize()
	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "AllianceBossTopView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	if nil == node then
		MyPrint("nil == node !!!")
		return false
	end
	self:setContentSize(node:getContentSize())
	self:addChild(node)

	self:createTabViewTop()
	self:createTabViewDown()
	self:setupSelServer()
	self.m_tableViewTop:reloadData()
	 
	self.m_localButton:setTitleForState(getLang("175431"),cc.CONTROL_STATE_NORMAL)
	self.m_allButton:setTitleForState(getLang("175432"),cc.CONTROL_STATE_NORMAL)

	self.m_localButton:setTitleForState(getLang("175431"),cc.CONTROL_STATE_SELECTED)
	self.m_allButton:setTitleForState(getLang("175432"),cc.CONTROL_STATE_SELECTED)

	self.m_localButton:setTitleForState(getLang("175431"),cc.CONTROL_STATE_DISABLED)
	self.m_allButton:setTitleForState(getLang("175432"),cc.CONTROL_STATE_DISABLED)
	self:refresh()
	--CCSafeNotificationCenter:call("postNotification", "rank_group_select_change")
	return true
end

function AllianceBossRankView:refresh()

	MyPrint("XYLUA:refresh", self.curGroupId,self.curSelServer)
	 


	self.rankArray = AllianceBossController.getInstance():getRankData(self.curGroupId,self.curSelServer)
	 
	self.m_tableViewDown:reloadData()
	dump( self.rankArray ,"XYLUA_NetData:")
	
	MyPrint("XYLUA:refresh end", self.curGroupId,self.curSelServer)

end

 

--tabview down callback {
function AllianceBossRankView:cellSizeForTableBottom( view, idx )
	-- body
	return 640, 100
end

function AllianceBossRankView:tableCellAtIndexBottom( view, idx )
	-- body


	if self.rankArray==nil then
		return nil
    end



	idx = idx+1

	

    if idx > #self.rankArray then
		return nil
    end
    local cell = view:dequeueCell()

    if cell ~= nil then 
		cell:setData(self.rankArray[idx].type,self.rankArray[idx].data )
    else
        cell = myRequire("game.allianceBoss.AllianceBossRank_DownCell").new(self.rankArray[idx].type,self.rankArray[idx].data, self)
    end

    return cell
end

function AllianceBossRankView:numberOfCellsInTableViewBottom( view )
	-- body
	if self.rankArray == nil then
		return 0
	else
		return #self.rankArray
	end
end
--tabview down callback }

--tabview top callback {
function AllianceBossRankView:cellSizeForTable( view, idx )

	return 190, 160
end

function AllianceBossRankView:tableCellAtIndex( view, idx )

	idx = idx+1
	if idx > #self.groupData then
		return nil
	end
	local cell = view:dequeueCell()
	if cell ~= nil then
		cell:setData(self.groupData[idx])
	else
		cell =myRequire("game.allianceBoss.AllianceBossRank_TopCell").new(self.groupData[idx], self)
	end
	return cell
end

function AllianceBossRankView:numberOfCellsInTableView( view )

	return #self.groupData
end

--tabview top callback }


function AllianceBossRankView:onEnter(  )

	local function onRefresh( ref )
		self:refresh()
	end
	local handler = self:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "allianceBoss_rank_flush")

	 
end

function AllianceBossRankView:onExit(  )

	CCSafeNotificationCenter:unregisterScriptObserver(self, "allianceBoss_rank_flush")
end




return AllianceBossRankView
