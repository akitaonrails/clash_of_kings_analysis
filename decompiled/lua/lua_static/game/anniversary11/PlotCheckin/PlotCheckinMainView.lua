--[[ 
    剧情打卡活动主界面
 ]]
local PlotController = require("game.anniversary11.PlotCheckin.PlotCheckinController"):getInstance()
local Utils = Drequire('game.formationTrain.utils.Utils')
local PlotCheckinTabCell = class("PlotCheckinTabCell",cc.Layer)
local PlotCheckinMainView =class("PlotCheckinMainView",cc.Layer)
function PlotCheckinMainView:create(viewSize)
    --活动图
    CCLoadSprite:call("loadDynamicResourceByName", "plotCheckin_face")
    local view = PlotCheckinMainView.new()
    Drequire("game.anniversary11.PlotCheckin.PlotCheckinMainView_ui"):create(view, 0, viewSize)

    if view:initView(viewSize) then
        return view
    end
end

function PlotCheckinMainView:initView(viewSize)
    self.itemCellArr = {}
    self.chooseIndex = 1
    self.lableIndex = 1
    self.lableMaxCount = 1
    self.strLength = 1
    self.isPlayPlot = false
    self.plotConfig = PlotController:getInstance():getPlotCheckinConfig()
    self.ui.m_rewardText:setString(getLang("53119869"))

    local fixHight = 1115 - viewSize.height
    self.fixHight = fixHight
    local size = self.ui.m_textBg:getContentSize()
    self.ui.m_textBg:setContentSize(cc.size(630, size.height - fixHight))
    -- self.ui.m_btnPageChoose:setContentSize(cc.size(560, 480 - self.fixHight))
    --self.ui.m_rewardNode:setVisible(false)
    return true
end

-- 返回数据刷新界面
function PlotCheckinMainView:refreshView()
   self:initPageTableView()
   self:refreshPageInfo()
   self:refreshBoxStatus()
   self:dealRewardData()
   self:updateTime()
end

function PlotCheckinMainView:initPageTableView()
    
    self.m_listTableView = Utils.createTableView({parent = self.ui.m_nodeReward, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable_tab(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex_tab(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView_tab(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function PlotCheckinMainView:switchPlotTabs(chooseIndex)
    if self.isPlayPlot then return end
    self.chooseIndex = chooseIndex
    for index, node in ipairs(self.itemCellArr) do
        if index == chooseIndex then
            node:setSelectStatus(true)
        else
            node:setSelectStatus(false)
        end
    end
    self:refreshPageInfo()
    self:dealRewardData()
    self:refreshBoxStatus()
end

function PlotCheckinMainView:refreshPageInfo()
    self.strLength = 1
    self.lableIndex = 1
    -- self.ui.m_btnPageChoose:setVisible(false)
    local pageData = self.plotConfig[self.chooseIndex]
    self.ui.m_plotName:setString(getLang(pageData.page_title))
    local img = CCLoadSprite:call("loadResource", pageData.page_bg)
    self.ui.m_plotBg:setSpriteFrame(img)
    --local straa = "616"
    if cc.UserDefault:getInstance():getStringForKey("PlotCheckin_showStarAnim_"..self.chooseIndex, "") ~= "1" then 
        -- 第一次播放剧情动画
        self.ui.m_btnRewards:setEnabled(false)
        local view = Drequire("game.anniversary11.PlotCheckin.PlotCheckinStarAnim"):create({title = pageData.page_title})
        PopupViewController:addPopupView(view)
        -- 状态存本地
        cc.UserDefault:getInstance():setStringForKey("PlotCheckin_showStarAnim_"..self.chooseIndex, "1")
        PlotController:getInstance():pushUpdateTipCountMsg(true)
        return false
	end

    if cc.UserDefault:getInstance():getStringForKey("PlotCheckin_showStarText"..self.chooseIndex, "") ~= "1" then
        self.isPlayPlot = true
        -- 第一次播放剧情文字
        self:refreshPageActionLable()
        -- 箭头晃动动画
        -- self:jumpAnimation(self.ui.m_btnPageUp)
        -- 添加转存标记
        cc.UserDefault:getInstance():setStringForKey("PlotCheckin_showStarText"..self.chooseIndex, "1")
    else
        self:initPageListLable()
	end
end

function PlotCheckinMainView:jumpAnimation(node)
    local action = cc.Sequence:create(
        cc.MoveBy:create(0.2, cc.p(0, 20)),
        cc.MoveBy:create(0.3, cc.p(0, -20)),
        cc.DelayTime:create(0.5)
    )
    node:runAction(cc.RepeatForever:create(action))
end

function PlotCheckinMainView:initPageListLable()
    self.ui.m_lableNode:removeAllChildren()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    self.ui.m_lbDialog:setString("")
    -- self.ui.m_btnPageUp:setVisible(false)
    -- self.ui.m_btnPageUp:stopAllActions()
    self.ui.m_btnRewards:setEnabled(true)
    -- self.ui.m_btnPageChoose:setVisible(false)
    local pageData = self.plotConfig[self.chooseIndex]
    
    local strValue = getLang(pageData.page_desc_sum)
    local ts = cc.size(540, 480 - self.fixHight)
    local tcolor = cc.c3b(150,137,109)
    local fs = 20
    local resLabel = utils.getExtendClass("adaptLabelTTF").create(strValue,ts,{tcolor,fs})
    self.ui.m_lableNode:addChild(resLabel)

end

function PlotCheckinMainView:refreshPageActionLable()
    self.ui.m_lableNode:removeAllChildren()
    -- self.ui.m_btnPageUp:setVisible(true)
    -- self.ui.m_btnPageChoose:setVisible(true)
    self.ui.m_btnRewards:setEnabled(false)
    local pageData = self.plotConfig[self.chooseIndex]
    local strArr = string.split(pageData.page_desc2,"|")
    self.strLength = #strArr

    if self.lableIndex > #strArr then
        self:initPageListLable()
        return false -- 已经翻到最后一页
    end
    local str = strArr[self.lableIndex]
    self:playTextAction(self.ui.m_lbDialog,getLang(str))
    
end

-- 刷新章节宝箱领取状态
-- 领奖状态 0未达到领取条件 1 可领奖 2 已领取
function PlotCheckinMainView:refreshBoxStatus()
    -- PlotController:getInstance():checkAndShowGuideView(self.plotConfig[4])
    local rewardData = PlotController.rewards
    if not rewardData then return end
    self.ui.m_btnRewards:setEnabled(true)
    local status = rewardData[self.chooseIndex].state
    local isGet = status == "2" and true or false
    
    self.ui.m_isGetImg:setVisible(isGet)
    local btnStr = isGet and "" or getLang("101313")
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnRewards, btnStr)
    -- self.ui.m_btnRewards:setVisible(not isGet)
    --CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardBox,  not isCanGet)
    if status == "1" and self.strLength == self.lableIndex then
        self.ui.m_btnRewards:setEnabled(true)
    else
        self.ui.m_btnRewards:setEnabled(false)
    end
end

function PlotCheckinMainView:getRewardBack()
    self:refreshBoxStatus()
    self.m_tableView:reloadData()
end

--文字打字机效果
function PlotCheckinMainView:playTextAction(label,desc)

    local index = 1  
    local endIndex = 1               
    local len = string.len(desc)
    local function update(dt) 
            if index > len then
                self:getScheduler():unscheduleScriptEntry(self.entry)
                self.entry = nil
                if self.strLength == self.lableIndex then
                    self.isPlayPlot = false
                    self:initPageListLable()
                    if self.plotConfig[self.chooseIndex].dialog == "" then

                    else
                        PlotController:getInstance():checkAndShowGuideView(self.plotConfig[self.chooseIndex])
                    end
                else
                    self.lableIndex = self.lableIndex + 1
                    self:refreshPageActionLable()
                end
            else
                endIndex = index + self:getBytes(desc,index) -1
                local str = string.sub(desc,1,endIndex)
                label:setString(str)
                index = endIndex + 1
            end
     end
     if self.entry then
         self:getScheduler():unscheduleScriptEntry(self.entry)
         self.entry = nil
     end
     self.entry = self:getScheduler():scheduleScriptFunc(update, 0.08, false)
    
end

function PlotCheckinMainView:getBytes(str,idx)
    --字符转ASCII码->字节数
   if not str then
      return 0
   end
   local code = string.byte(str, idx)
   if code < 127 then
      return 1
   elseif code <= 223 then
      return 2
   elseif code <= 239 then
      return 3
   elseif code <= 247 then
      return 4
   else
   -- 讲道理不会走到这里^_^
      return 0
   end
end

-- 更新活动倒计时
function PlotCheckinMainView:updateTime()
    -- 剩余时间
    self.v_endTime = (PlotController.endTime or 0) / 1000
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end 
end

-- 更新剩余时间
function PlotCheckinMainView:updateStamp(  )
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        utils.attachCDForLabel( self.ui.m_labelStamp, _time,nil,nil,nil,'4250152')
        -- self.ui.m_labelStamp:setString(format_time(_time))	--182078=剩余时间:{0}
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

-- 点击翻页
function PlotCheckinMainView:onClickBtnPageUp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.lableIndex = self.lableIndex + 1
    self:refreshPageActionLable()
end

-- 点击领奖
function PlotCheckinMainView:onBtnGetRewards( )
    if  self.lableIndex >= self.strLength then
        local actData =  PlotController.rewards[self.chooseIndex]
        if not actData then return end
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        PlotController:requestPlotRewards(actData.stage)
        self.ui.m_btnRewards:setEnabled(false)
    end
end

-- 点击信息
function PlotCheckinMainView:onClickBtnInfo( )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("53119885")
    params.info = getLang("53119886",desc) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function PlotCheckinMainView:onEnter()
     gNotifierCenter:listen("PlotCheckinTabCell_chooseIndex", self.switchPlotTabs, self)
     gNotifierCenter:listen("PlotCheckin_GetDataBack", self.refreshView, self)
     gNotifierCenter:listen("PlotCheckin_GetRewardsBack", self.getRewardBack, self)
     gNotifierCenter:listen("PlotCheckin_starAnimClose", self.refreshPageInfo, self)
     PlotController:requestPlotData()
end

function PlotCheckinMainView:onExit()
    gNotifierCenter:ignore("PlotCheckinTabCell_chooseIndex", self.switchPlotTabs, self)
    gNotifierCenter:ignore("PlotCheckin_GetDataBack", self.refreshView, self)
    gNotifierCenter:ignore("PlotCheckin_GetRewardsBack", self.getRewardBack, self)
    gNotifierCenter:ignore("PlotCheckin_starAnimClose", self.refreshPageInfo, self)
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function PlotCheckinMainView:dealRewardData()
    -- body
    local rwdData = PlotController.rewardsCfg[self.chooseIndex]
    if not rwdData then
        return
    end
    
    self.m_listData = {}
    for i,v in ipairs(rwdData) do
        table.insert(self.m_listData, v)
    end
    self.m_listTableView:reloadData()
end

function PlotCheckinMainView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function PlotCheckinMainView:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function PlotCheckinMainView:cellSizeForTable(tab, idx)
    return 70, 90
end

function PlotCheckinMainView:cellSizeForTable_tab(tab, idx)
	return 110,100
end 

function PlotCheckinMainView:tableCellAtIndex_tab(tab, idx)
    local luaIndex  = idx +1 
	local itemData =  self.plotConfig[luaIndex]
    local rewardData = PlotController.rewards[luaIndex]
    local isLock = (GlobalData:call("getTimeStamp") - tonumber(rewardData.start_time)/1000) < 0 and true or false
    local status = rewardData.state
    local start_time = rewardData.start_time

	local cell = tab:dequeueCell()
	if not cell then
		cell = PlotCheckinTabCell:create() --默认为0
        self.itemCellArr[luaIndex] = cell
	end
    local info = {
        status = status,
        isLock = isLock,
        chooseIndex = self.chooseIndex,
        luaIndex = luaIndex,
        endIndex = #self.plotConfig,
        start_time = start_time
    }
	cell:refreshCell(itemData,info)
	return cell
end 

function PlotCheckinMainView:numberOfCellsInTableView_tab(tab)
    return #self.plotConfig
end 

---------------------PlotCheckinTabCell-----------------------

function PlotCheckinTabCell:create()
	  
    local view = PlotCheckinTabCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"PlotCheckinTabCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function PlotCheckinTabCell:init()

	return true 
end 
-- 领奖状态 0未达到领取条件 1 可领奖 2 已领取
function PlotCheckinTabCell:refreshCell(params,info)
    self.index = info.luaIndex
    self.isLock = info.isLock
    self.start_time = info.start_time
	-- self.ui.m_mapName:setString(getLang(params.name))
    local isGet = false
    if info.status == "2" then
        isGet = true
    end
    self.ui.m_isGetImg:setVisible(isGet)

    if self.index == info.chooseIndex then
        self.ui.m_selectSpr:setVisible(true)
    end
    if self.index == info.endIndex then
        self.ui.m_imgLine:setVisible(false)
    end
    local tabIconArr = string.split(params.page_icon,"|")
    local tabIcon = self.isLock and "plot_checkClose.png" or "plot_checkOpen.png"
    local img = CCLoadSprite:call("loadResource", tabIcon)
    self.ui.m_tabImg:setSpriteFrame(img)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    if not self.touchLayer then
        self.touchLayer = cc.Layer:create()
        self:addChild(self.touchLayer)
        self.touchLayer:registerScriptTouchHandler(touchHandle)
        self.touchLayer:setTouchEnabled(true)
        self.touchLayer:setSwallowsTouches(false)
    end
end 

function PlotCheckinTabCell:setSelectStatus(status)
    self.ui.m_selectSpr:setVisible(status)
end 

function PlotCheckinTabCell:onTouchBegan(x, y)
    
	if (isTouchInside(self.ui.m_tabImg, x, y)) then
		if self.isLock then
            local _stamp = GlobalData:call("getTimeStamp")
            local _time = (tonumber(self.start_time) / 1000) - _stamp
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("9711726",format_time(_time)))
            return false
        end
		self.m_touchPoint = ccp(x, y)
		return true
	end
	return false
end

function PlotCheckinTabCell:onTouchEnded(x, y)
	--if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if not isTouchInside(self.ui.m_tabImg, x, y) then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    gNotifierCenter:trigger("PlotCheckinTabCell_chooseIndex",self.index)
end

return PlotCheckinMainView