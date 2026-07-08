-- 三周年活动，开启界面实时刷新，不缓存 by sxy
--服务端一次性发送所有周的数据，如没发的就是未开启，点击提示下就可以
--服务端发送的最后一个是当前激活状态的
--当前周高亮显示，前面的过期周活动也可以点击，但只是显示用,不可做具体操作
--文档 docs/运营文档/谭资文档/活动OL - 三周年活动面板.谭资
local helpApi = myRequire("game.anniversary3.anniversary3help")

local WEEK_COUNT = 2 --几个周活动
--派生
local Anniversary3view = class("Anniversary3view", function (  )
	return PopupBaseView:call("create")
	end)


--构造
function Anniversary3view:ctor( )
	self.m_tableViewTask = nil
	self.curSel=1 --1～4 周年 
 
end

function Anniversary3view.create(  )
	 
	local ret = Anniversary3view.new( )
	if ret:initView() ~= true then
		ret = nil
	end
	return ret
end

--初始化
function Anniversary3view:initView(   )

	self:init(true, 0)
	-- self:setHDPanelFlag(true)

	 
	local winsize = cc.Director:getInstance():getIFWinSize()
	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "ActivityThreeYearView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	if nil == node then
		MyPrint("XYLUA ERROR:nil == node !!!")
		return false
	end
	self:setContentSize(node:getContentSize())
	self:addChild(node)

	 
	self:initForPostMessage()
	self:createAnniversaryTab()
	self.m_progressSprite:setScaleX(0.0)

-- 发送消息
     myRequire("game.anniversary3.anniversary3cmd")("cmdAnniversary3"):send()
	 
	 self:initBaseBox()
	--CCSafeNotificationCenter:call("postNotification", "rank_group_select_change")
	GameController:call("getInstance"):call("showWaitInterface",self.m_particleNode11)
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityIcon")
	CCLoadSprite:call("loadDynamicResourceByName", "ItemIcon")
	



	local function numberOfGridsInCell( tab )
		return 1
	end

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = numberOfGridsInCell
    delegate.gridSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end


    local winsize = cc.Director:getInstance():getIFWinSize()
   	self.m_listNode:setContentSize(CCSize(640,winsize.height-300))
   	if CCCommonUtilsForLua:call("isIosAndroidPad") then
   		self.m_listNode:setContentSize(CCSize(640,winsize.height/(winsize.width/640)-300))
	 	self:setScale(winsize.width/640)
	 	-- self.m_tableViewTask:setContentSize(CCSize(640,562))
	 	-- self.m_tableViewTask:setPosition(cc.p(0, 280))
	 	-- self.m_listNode:setPositionY(1480)
	end
    local list_size  = self.m_listNode:getContentSize()
    MyPrint("list_size222",list_size.width,"h ",list_size.height)
	self.m_tableViewTask = require("game.utility.TableViewMultiCol").new(CCSize(list_size.width,list_size.height))
	self.m_tableViewTask:setDelegate(delegate)

	self.m_tableViewTask:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableViewTask:setVerticalFillOrder(kCCTableViewFillTopDown)
	self.m_tableViewTask:setSwallowsTouches(true)
	self.m_listNode:addChild(self.m_tableViewTask)
	self.m_tableViewTask:setPosition(cc.p(0, winsize.height-852))
	self.m_tableViewTask:setAnchorPoint(cc.p(0,1))

	self:setIsHDPanel(true)
	-- if CCCommonUtilsForLua:call("isIosAndroidPad") then
	--  	local winsize = cc.Director:getInstance():getIFWinSize()
	--  	self:setScale(winsize.width/640)
	--  	self.m_tableViewTask:setContentSize(CCSize(640,562))
	--  	self.m_listNode:setPositionY(18)
	-- end
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
	-- touchLayer:setSwallowsTouches(true)
	return true
end

function Anniversary3view:initBaseBox( ... )
	local grayBoxIdx = 1
	for i = 1,5 do
		local btnOpen = self["m_boxOpenSprite" ..tostring( i ) ]
		local btnNormal = self["m_boxSprite" ..tostring( i ) ]
		btnOpen:setVisible( false )
		btnNormal:setVisible( true)
		if i>grayBoxIdx then
			btnNormal:setColor(  cc.c3b(128,128,128) )
		else
			btnNormal:setColor(  cc.c3b(255,255,255) )
		end
	end 

	
end

function Anniversary3view:onTouchBegan(x, y)
	return true
end
--收到网络数据刷新ui
function Anniversary3view:onTouchEnded(x, y)

end

function Anniversary3view:refreshFromData(params)

	
	self.cmdData = helpApi.cmdDataToLua(params)
	dump(self.cmdData,"Anniversary3view cmdData")
	if self.cmdData == nil then
		MyPrint("XYLUA ERROR:Anniversary3view:refreshFromData params not anniversary_array")
		return
	end

 	self:refreshUI(#self.cmdData.weekDataArray4)

end

--收到获取宝箱网络数据刷新ui
function Anniversary3view:refreshBoxStateFromData(params)

	local luaData = dictToLuaTable(params)
	dump(luaData, "XYLUA Box Message")
	if luaData.success ~= "1" then
		MyPrint("XYLUA ERROR Anniversary3view:refreshBoxStateFromData:",luaData.success,luaData.box_index)
		return
	end
	--修改当前激活数据
	local curWeekData = self.cmdData.weekDataArray4[#self.cmdData.weekDataArray4]
	local boxGetStateArray = curWeekData.box_already_taken
	local boxIndex = luaData.box_index
	boxGetStateArray[boxIndex] = "1"
 	self:refreshBoxUI()
 	MyPrint("XYLUA: getBox OK", boxIndex)

end
-- "weekDataArray4" = {
-- [10:34:29.297][104df1c0][CRI](LUA) $$$ -         1 = {
-- [10:34:29.308][104df1c0][CRI](LUA) $$$ -             "box_already_taken" = *MAX NESTING*
-- [10:34:29.308][104df1c0][CRI](LUA) $$$ -             "box_score"         = "0"
-- [10:34:29.308][104df1c0][CRI](LUA) $$$ -             "isActive"          = false
-- [10:34:29.308][104df1c0][CRI](LUA) $$$ -             "taskDataArray" = *MAX NESTING*
-- [10:34:29.308][104df1c0][CRI](LUA) $$$ -             "task_data" = *MAX NESTING*
-- [10:34:29.308][104df1c0][CRI](LUA) $$$ -             "week_id"           = "9055501"
-- [10:34:29.308][104df1c0][CRI](LUA) $$$ -         }
-- [10:34:29.309][104df1c0][CRI](LUA) $$$ -         2 = {
-- [10:34:29.309][104df1c0][CRI](LUA) $$$ -             "box_already_taken" = *MAX NESTING*
-- [10:34:29.309][104df1c0][CRI](LUA) $$$ -             "box_score"         = "0"
-- [10:34:29.309][104df1c0][CRI](LUA) $$$ -             "isActive"          = true
-- [10:34:29.309][104df1c0][CRI](LUA) $$$ -             "taskDataArray" = *MAX NESTING*
-- [10:34:29.309][104df1c0][CRI](LUA) $$$ -             "task_data" = *MAX NESTING*
-- [10:34:29.309][104df1c0][CRI](LUA) $$$ -             "week_id"           = "9055502"
-- [10:34:29.309][104df1c0][CRI](LUA) $$$ -         }
-- [10:34:29.309][104df1c0][CRI](LUA) $$$ -     }


--刷新整体ui
function Anniversary3view:refreshUI(curSel)
	MyPrint("XYLUA:refreshUI")
	self.curSel = curSel
	CCSafeNotificationCenter:call("postNotification", "Anniversary3cell_change")


	local curTaskData = self.cmdData.weekDataArray4[self.curSel].taskDataArray

	 
	for iChildTask ,vChildData in ipairs(curTaskData) do
		--MyPrint( "XYLUA:all",iChildTask, vChildData.isMain )
	end
	MyPrint("XYLUA: taskCount", #curTaskData)
	self:createTaskTab()
	
	self:refreshBoxUI()

    --刷新最顶部四个周按钮状态
	for i=1,WEEK_COUNT,1 do 
		 
		local btnState = "no"
		if i == #self.cmdData.weekDataArray4 then
			btnState="active"
		elseif i<#self.cmdData.weekDataArray4 then
			btnState="active"
		end
		self.topTableView[i]:setState(btnState)
	end  
end

--创建下边的任务控件
function Anniversary3view:createTaskTab()

	-- if self.m_tableViewTask ~= nil then
	-- 	self.m_tableViewTask:removeFromParent()
	-- end



	-- local function cellSizeForTable( view, idx )
	-- 	return self:cellSizeForTable(view, idx)
	-- end

	-- local function tableCellAtIndex( view, idx )
	-- 	return self:tableCellAtIndex(view, idx)
	-- end

	-- local function numberOfCellsInTableView( view )
	-- 	return self:numberOfCellsInTableView(view)
	-- end



	self.m_tableViewTask:reloadData()
	-- self.m_tableViewTask:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	-- self.m_tableViewTask:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	-- self.m_tableViewTask:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
end

--创建最上边的周年控件
function Anniversary3view:createAnniversaryTab()

	self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setViewSize(self.m_btnListNode:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView:setAnchorPoint(cc.p(0, 0))
    self.m_scrollView:setClippingToBounds(false)
    self.m_scrollView:setSwallowsTouches(true)
	
	self.m_btnListNode:addChild(self.m_scrollView)

	self.topTableView = {}
	local width = 0
	for i=1,WEEK_COUNT,1 do 
		 
		local cell= myRequire("game.anniversary3.anniversary3cell").new(i,self,"no")
		self.m_scrollView:addChild(cell)
		cell:setPositionX(width)
		width = width+cell:getContentSize().width
		self.topTableView[i] = cell
		self.topTableView[i]:setState("active")--设定初始化状态
	end  

	self.m_scrollView:setContentSize(cc.size(width, self.m_btnListNode:getContentSize().height))

end

--这一堆代码 就仅仅为了能收个消息。。。代价忒特么大了 {
function Anniversary3view:initForPostMessage(params)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)
end

function Anniversary3view:onEnter(  )
	self:setTitleName(_lang("153717"))
	local function onRefreshData( dict )
		self:refreshFromData(dict)
	end
	
	local handler = self:registerHandler(onRefreshData)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "Anniversary3view:refresh")

	local function onRefreshBoxData( dict )
		self:refreshBoxStateFromData(dict)
	end
	
	local handlerBox = self:registerHandler(onRefreshBoxData)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerBox, "Anniversary3view:getBox")

	local function onGetRwdDetailBack( ref )
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function Anniversary3view:onExit(  )
	-- body
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Anniversary3view:refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Anniversary3view:getBox")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
--这一堆代码 就仅仅为了能收个消息。。。代价忒特么大了 }



--tabview  callback {
function Anniversary3view:cellSizeForTable( view, idx )
	if idx == nil then 
		return 0,0
	end
	idx = idx+1
	local taskDataArray = self.cmdData.weekDataArray4[self.curSel].taskDataArray
	 
	if taskDataArray[idx].isMain then --主任务
		return 640, 190
	else
		return 640, 70
	end
end

function Anniversary3view:tableCellAtIndex( view, idx )
	MyPrint("Anniversary3view:tableCellAtIndex  ,",idx)
	idx = idx+1
	helpApi.Assert(self.curSel <= #self.cmdData.weekDataArray4)
	local taskDataArray = self.cmdData.weekDataArray4[self.curSel].taskDataArray
	local isActive = self.cmdData.weekDataArray4[self.curSel].isActive
	if idx > #taskDataArray then
		MyPrint("XYLUA: LenError",idx, #taskDataArray)
	 	return nil
	end
	
	local cell = view:dequeueGrid()
	if cell ~= nil then
		cell:setData(taskDataArray[idx],isActive)
	 else
	 	cell =myRequire("game.anniversary3.anniversary3task").new(taskDataArray[idx], self,isActive)
	 end

	return cell
end

function Anniversary3view:numberOfCellsInTableView( view )

	local curTaskData = self.cmdData.weekDataArray4[self.curSel].taskDataArray
	return #curTaskData
	 
end

--tabview  callback }

--宝箱逻辑{

--宝箱数量 跟策划暂定5个，如数量调整，需要修改代码，按钮响应部分
local Box_Numbers = 5  

--刷新宝箱积分进度ui 注意5个积分点并不是均匀的，需要单独计算最后一个段的比例
--   -----*-----*-----*-----*-----*
function Anniversary3view:refreshBoxUI( )
	local curWeekData = self.cmdData.weekDataArray4[self.curSel]
	dump(self.cmdData.weekDataArray4,"self.cmdData.weekDataArray4")
	dump(curWeekData,"curWeekData")

	curWeekData.box_score = tonumber(curWeekData.box_score)
	
	local curBoxScore = tonumber(curWeekData.box_score)
	local boxGetStateArray = curWeekData.box_already_taken
	--新增变量 判断是否是没积分的
	curWeekData.box_is_active = {}
	MyPrint("XYLUA box:", #boxGetStateArray, curBoxScore)
	helpApi.Assert(#boxGetStateArray == Box_Numbers)
	local scoreArray  = curWeekData.xml_score_array
	local needArray = curWeekData.xml_score_array_need

	dump(curWeekData.xml_score_array,"curWeekData.xml_score_array")
	dump(curWeekData.xml_box_reward,"curWeekData.xml_box_reward")
	helpApi.Assert(#scoreArray==Box_Numbers and #needArray==Box_Numbers)


	--dump( boxGetStateArray)
	--dump( scoreArray)
	--dump( needArray)
	local totalRate = 0

	local  One_Rate = 1.0/Box_Numbers -- 单格比例
	if curBoxScore >= scoreArray[Box_Numbers] then --已满
		totalRate=1.0
	elseif curBoxScore <= scoreArray[1] then  --第一个
		totalRate = curBoxScore/needArray[1]*One_Rate
	else

		local curScoreEndIdx = 1

		for i,score in ipairs( scoreArray ) do
			if curBoxScore >= score   then
				curScoreEndIdx = i+1
			end
		end
		helpApi.Assert( curScoreEndIdx ~= 1)
		--当前段比例
		local curScoreRate = (curBoxScore - scoreArray[curScoreEndIdx-1] ) / needArray[curScoreEndIdx] *One_Rate
 
		--总比例
		totalRate = One_Rate * (curScoreEndIdx-1) + curScoreRate
	end
	
	self.m_progressSprite:setScaleX(0.0)

	--来个动画
	 local sc = cc.ScaleTo:create(0.5, totalRate, self.m_progressSprite:getScaleY())
	self.m_progressSprite:runAction(sc)

	--设置文本
	for i=1,Box_Numbers,1 do
		self[ "m_pLabelTTF"..tostring( 38+i-1) ] :setString( tostring(scoreArray[i])  )
	end

	self.m_pLabelTTF43:setString("0")
	--self.m_numLabel:setString( tostring(scoreArray[Box_Numbers]) )

	--设置五个箱子状态
	 
	local grayBoxIdx =  math.floor(totalRate/One_Rate)
	for i,score in ipairs( boxGetStateArray ) do
		local btnOpen = self["m_boxOpenSprite" ..tostring( i ) ]
		local btnNormal = self["m_boxSprite" ..tostring( i ) ]
		btnOpen:setVisible( score=="1"  )
		btnNormal:setVisible( score == "0")
		if i>grayBoxIdx then
			-- btnNormal:setColor(  cc.c3b(128,128,128) )
			curWeekData.box_is_active[i] = false --未激活

  			CCCommonUtilsForLua:call("setSpriteGray", btnNormal, true)
		else
			-- btnNormal:setColor(  cc.c3b(255,255,255) )
			curWeekData.box_is_active[i] = true
			CCCommonUtilsForLua:call("setSpriteGray", btnNormal, false)
		end
		 
	end 
	self:sendGetRewardDetail(curWeekData.xml_box_reward)
end

function Anniversary3view:sendGetRewardDetail(rewardlist)
	self.rewardDict = {}
	for k,v in pairs(rewardlist) do 
		local reward_id = tostring(v)

		local rwd = GlobalData:call("getCachedRewardData", reward_id)
		self.rwdData = arrayToLuaTable(rwd)
		if #self.rwdData == 0 then 
			GlobalData:call("checkAndRequestRewardData", reward_id)
		else
			self:getRewardDetailBack(CCString:create(reward_id))
		end
	end
end

function Anniversary3view:getRewardDetailBack(ref)
	local rwdId = ref:getCString()
	if rwdId == "" then
		MyPrint("reward id is lost ")
		return 
	end
	local rwd = GlobalData:call("getCachedRewardData", rwdId)
	local m_rwdData = arrayToLuaTable(rwd)
	self.rewardDict[rwdId] =  m_rwdData
	dump(self.rewardDict,"self.rewardDict")
end
 
function Anniversary3view:showRewardDetail(index)
	local curWeekData = self.cmdData.weekDataArray4[self.curSel]
	if curWeekData == nil or curWeekData.xml_box_reward == nil or #curWeekData.xml_box_reward < index  then 
		MyPrint("ERROR in showRewardDetail")
		return
	end
	local rewardid = curWeekData.xml_box_reward[index]
	local detailData = self.rewardDict[rewardid] 
	dump(detailData,"detailData")
	if detailData ~= nil and #detailData > 0 then 
		myRequire("game.CommonPopup.RewardShowView")
		local view = RewardShowView.create(detailData, getLang("153717"))
		PopupViewController:call("addPopupView", view)
	end
end
--点击箱子函数的处理
function Anniversary3view:clickIndex( clickIndex1_5 )

	if self.cmdData == nil then
		return 
	end

	--不是当前周活动不领取
	local isActive = self.cmdData.weekDataArray4[self.curSel].isActive
	if isActive==false then
		
		return
	end

	helpApi.Assert( clickIndex1_5>=1 and clickIndex1_5<=Box_Numbers )
	local curWeekData = self.cmdData.weekDataArray4[self.curSel]
	local boxGetStateArray = curWeekData.box_already_taken
	helpApi.Assert(#boxGetStateArray == Box_Numbers)

	--发送个领箱子消息就行了
	if boxGetStateArray[clickIndex1_5] == "0" and curWeekData.box_is_active[clickIndex1_5] then
		myRequire("game.anniversary3.anniversary3cmd")("cmdAnniversary3Box",clickIndex1_5):send()
	else
		self:showRewardDetail(clickIndex1_5)
	end
	MyPrint("XYLUA:clickIndex ",clickIndex1_5)
end

--五个宝箱按钮响应
function Anniversary3view:m_boxButton1Click()
	MyPrint("Anniversary3view:m_boxButton1Click")
	self:clickIndex(1)
end

function Anniversary3view:m_boxButton2Click()
	self:clickIndex(2)
end
 
function Anniversary3view:m_boxButton3Click()
	self:clickIndex(3)
end

function Anniversary3view:m_boxButton4Click()
	self:clickIndex(4)
end

function Anniversary3view:m_boxButton5Click()
	self:clickIndex(5)
end

function Anniversary3view:onTipBtnClick( )
	FaqHelper:call("getInstance"):call("showSingleFAQ", "45271")
end

--宝箱逻辑}
return Anniversary3view
