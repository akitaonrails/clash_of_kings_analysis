---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟任务视图类Cell
---------------------------------------------------------------------------------------------
local PveTaskSeasonCell = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
PveTaskSeasonCell.__index = PveTaskSeasonCell
---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟任务视图类
---------------------------------------------------------------------------------------------
local PveTaskSeasonLayer = class("PveTaskSeasonLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskSeasonLayer:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveTaskDailyLayer.ccbi",0,viewSize,true,{
    })
	self:initView()
    self.m_parentView = params.parentView
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveTaskSeasonLayer:initView()
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_commond = self.m_pveTaskMgr:getTaskCommod()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_REWARD_BACK, self.refreshView, self)
    self.getTaskInfo = self.m_query:checkGetTaskRewardByType('2')
    self.m_data = {}
    self.m_oldData = {}
    self:initTableView()
    self.m_commond:reqPveTaskData(2)
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveTaskSeasonLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
   -- registerScriptObserver(self, self.refreshView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveTaskSeasonLayer:onExit()
    gNotifierCenter:ignoreScope(self)
   -- unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveTaskSeasonLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
-- refreshView -- 刷新视图
function PveTaskSeasonLayer:refreshView()
    self.m_data = {}
    self.m_finishData = {} -- 已经领取的数据
    local data = self.m_query:getSeasonData()
    self:sortData(data,1)
    data = self.m_query:getSeasonKingData()
    self:sortData(data,2)
    table.sort( self.m_data, function (a, b)
        return tonumber(a.data.oder) < tonumber(b.data.oder)
    end)
    table.sort( self.m_finishData, function (a, b)
        return tonumber(a.data.oder) < tonumber(b.data.oder)
    end)
    for key, v in pairs(self.m_finishData) do
        table.insert(self.m_data,v)
    end
    -- refresh middle list item
	if not table.isNilOrEmpty( self.m_data ) then
		local innerContainer = self.m_tableView:getChildren()[1]
		local prevePosY = innerContainer:getPositionY()

		self.m_tableView:reloadData()
		if not self.m_hadInit then
			self.m_hadInit = true
		else
            local offset = 0
            if  #self.m_oldData > 0 and  #self.m_oldData  < #self.m_data then
                offset = 148 --每次会多刷出一个任务
            end
			innerContainer:setPositionY( prevePosY - offset )
			self.m_tableView:scrollViewDidScroll(self.m_tableView)
		end
       
	end
    self.m_oldData = self.m_data
    -- 红点
    -- self.ui.m_listView:setContentOffset(offset)
    -- local info = table.find(data, function(cur)
    --     return cur.state == '1'
    -- end)
    -- self.m_parentView.ui.m_redDot2:setVisible(not not info)
end
-- 按照group递进显示
function PveTaskSeasonLayer:sortData(data,type)
    table.sort( data, function (a, b)
        return tonumber(a.oder) < tonumber(b.oder)
    end)
    for key, v in pairs(data) do
        local config = self.m_query:getLocalPveTaskSeasonInfo(v.taskId)
        local _data = {
            type = type,
            data = v,
            group = tonumber(config.group)
        }  
        if v.state ~= '2' and not table.find(self.m_data,function ( cur )
            return tonumber(config.group) == cur.group
        end) then
            table.insert(self.m_data,_data)
        elseif v.state == '2' then
            table.insert(self.m_finishData,_data)
        end
    end
end
-- initTableView -- 初始化tableview
function PveTaskSeasonLayer:initTableView()
    self.ui.m_listView:removeAllChildren()
    --self.m_scrollView = cc.ScrollView:create()
    self.viewSize = self.ui.m_listView:getContentSize()
    -- self.m_scrollView:setViewSize(self.viewSize)
	-- self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    -- self.m_scrollView:ignoreAnchorPointForPosition(true)
    -- self.m_scrollView:setClippingToBounds(true)
    -- self.m_scrollView:setBounceable(true)
    -- self.ui.m_listView:addChild(self.m_scrollView) 
    self.m_tableView = cc.TableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listView:addChild(self.m_tableView)

end

function PveTaskSeasonLayer:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end
	
	if idx == 0 and self.getTaskInfo.get == "0" then
		return 640, 228	
	else	
		return 640, 148	
	end
end

function PveTaskSeasonLayer:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:refreshCell(self.m_data[idx+1],idx,self.getTaskInfo)
		end
	else
		cell = cc.TableViewCell:create()
		local node = PveTaskSeasonCell:create()
        if node then
            node:refreshCell(self.m_data[idx+1],idx,self.getTaskInfo)
            node:setTag(666)
		    cell:addChild(node)
        end
	end
	return cell
end

function PveTaskSeasonLayer:numberOfCellsInTableView(table)
	return #self.m_data  or 0
end

------------------------PveTaskSeasonCell-----------------------------
function PveTaskSeasonCell:create()
	local node = PveTaskSeasonCell.new()
	if (node:initNode()) then
		return node
	end
end
function PveTaskSeasonCell:initNode()
	local ccbUri = "PveTaskDailyCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
    --
    registerScriptObserver(self, self.showRewards, MSG_GET_REWARD_DETAIL_BACK)
    return true
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveTaskSeasonCell:refreshCell(data, idx,getTaskInfo)
    self.getTaskInfo = getTaskInfo
    self.m_info = data
    self.m_idx = idx
    local info = data.data
    local config = self.m_query:getLocalPveTaskSeasonInfo(info.taskId)
    local curNum = atoi(info.num) < atoi(config.num) and info.num or config.num
    self.m_proTxt:setString(curNum .. '/' .. config.num)
    self.m_resultTxtDes:setString(getLang(config.taskDialog, config.num,config.para1,config.para2))
    -- 设置颜色
    self.m_resultTxtDes:setColor(cc.c3b(249,255,97))
    self.m_proTxt:setColor(cc.c3b(222,222,222)) 
    -- 设置按钮状态
    self.m_redDot:setVisible(false)
    if info.state == '2' then
        self.m_btnGet:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnGet, getLang("9461630")) -- 9461630=已领取
    elseif info.state == '1' then
        self.m_btnGet:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnGet, getLang("9461629"))-- 9461629=领取
        self.m_redDot:setVisible(true)
    else
        self.m_btnGet:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnGet, getLang("9461629")) -- 9461628=前往
        CCCommonUtilsForLua:setSpriteGray(self.m_btnGet, true)
    end
    self.m_rewards = config.reward
    self:checkRewardIds()
    --self:showRewards()
    -- 不可领取的提示
    if self:getChildByTag(6666) then
        self:getChildByTag(6666):removeFromParent()
    end
	if idx == 0 and self.getTaskInfo.get == "0" then
        self:showTips(self.getTaskInfo.des)
    end
end

---------------------------------------------------------------------------------------------
-- showRewards -- 显示奖励
---------------------------------------------------------------------------------------------
function PveTaskSeasonCell:showRewards()
    local rewardData = {}
    XEvtTimer:getRewardById(self.m_rewards, function(rwdData)
        local data = {}
        for _, item in ipairs(rwdData) do
            table.insert(data, 1, {
                type = item.type,
                value = {
                    itemId = item.value.id,
                    num = item.value.num,
                }
            })
        end
        table.sort(data, function(d1, d2)
            local data1 = tonumber(d1.value.itemId)
            local data2 = tonumber(d2.value.itemId)
            return data1 > data2
        end)
        self.m_iconNode:removeAllChildren()
        local n1 = utils.getMultiRewardNode(data, { 450, "icon_kuang.png", 60, 100, 1, {cc.c3b(255, 255, 255), 18}, 6})
        self.m_iconNode:addChild(n1)
    end)

    -- local getRwTbl = function ()
	-- 	XEvtTimer:getRewardById(self.m_rewards, function(rwdData)
    --         rewardData = rwdData
    --     end)
	-- end

	-- local function callback()
	-- 	if #rewardData == 0 then
	-- 		getRwTbl()
	-- 	end
    --     doRefresh()
    -- end
    -- getRwTbl()
    -- performWithDelay(self, callback, 0.5)
end
---------------------------------------------------------------------------------------------
-- checkRewardIds -- 检索奖励
---------------------------------------------------------------------------------------------
function PveTaskSeasonCell:checkRewardIds()
   local rewardArr = {}
   local rwd = GlobalData:call("getCachedRewardData", self.m_rewards)
   local rwdData = arrayToLuaTable(rwd)
   if #rwdData == 0 then
       table.insert(rewardArr,self.m_rewards)
   end
   if #rewardArr > 0 then
       GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    else
        self:showRewards()
   end
end
---------------------------------------------------------------------------------------------
-- showTips -- 不可领取的提示    
---------------------------------------------------------------------------------------------
function PveTaskSeasonCell:showTips(des)
    local spr = CCLoadSprite:call("createSprite", "BattleReportBG_fengexian.png")
    spr:setAnchorPoint(cc.p(0, 0))
    spr:setTag(6666)
    spr:setPosition(cc.p(self.m_root:getContentSize().width/2 - spr:getContentSize().width/2, 148 + 15))
	self:addChild(spr)

	local label = CCLabelIF:call("create1", getLang(des))
    label:call("setFontSize", 18)
    label:call("setColor",cc.c3b(150,137,109))
    label:setAnchorPoint(ccp(0.5, 0))
    label:setPosition(self.m_root:getContentSize().width/2 - spr:getContentSize().width, 20)
	--spr:addChild(label)

	local labelName = cc.Marquee:createEasy( getLang(des), {x=0, y=0, width=600, height=30}, 18, 8)
    labelName:setPosition(self.m_root:getContentSize().width/2 - spr:getContentSize().width, 20)
    labelName:setAnchorPoint(ccp(0.5, 0))
    labelName:setColor(cc.c3b(150,137,109))
    --labelName:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    spr:addChild(labelName, 2)
end
---------------------------------------------------------------------------------------------
-- onClickGet -- 点击领取按钮
---------------------------------------------------------------------------------------------
function PveTaskSeasonCell:onClickGet()
    if self.getTaskInfo.get == "0" then
        LuaController:flyHint("", "", getLang(self.getTaskInfo.des))
        return
    end
    if self.m_info.data.state == '1' then
        PveTaskMgr.getInstance():getTaskCommod():reqPveTaskReward(2, self.m_info.data.taskId,"",self.m_info.type)
    else
        PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget(self.m_info.data.goType, self.m_info.data.goItemId)
    end
end

return PveTaskSeasonLayer