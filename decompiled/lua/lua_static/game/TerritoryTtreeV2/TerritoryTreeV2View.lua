 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')
local treeCtr = require("game.TerritoryTtreeV2.TerritoryTreeV2Ctl").getInstance()

local  TreeBuffCell  = class("TreeBuffCell",cc.Layer) 

local TerritoryTreeV2View = class("TerritoryTreeV2View", function( )
   return PopupBaseView:create()
end)

function TerritoryTreeV2View:create()
	loadCommonResource(504, true) 
	loadCommonResource(666, true) 
	CCLoadSprite:call("loadDynamicResourceByName", "alliance_tree_v2_face")
	local view = TerritoryTreeV2View.new()
	Drequire("game.TerritoryTtreeV2.TerritoryTreeV2View_ui"):create(view, 0)
--	utils.getExtendClass( "Template_ui" ):create(view,"TerritoryTreeV2View.ccbi",0,nil,true,nil)
	if view:initNode() then return view end
end

function  TerritoryTreeV2View:ctor()

end

function TerritoryTreeV2View:getSpine(spineName)

	local atlas = "sk_"..spineName..".atlas"
	local josn = spineName..".json"
   --'animation' 
  return   self:createAnimation(atlas,josn)
end 

function TerritoryTreeV2View:onTipBtnClick()
	FaqHelper:call("getInstance"):call("showSingleFAQ", "45333")
end


function TerritoryTreeV2View:createAnimation( fileName,jsonName)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end

function TerritoryTreeV2View:initNode( ) 
	local hasTree = AllianceManager:call("getInstance"):call("getHaveAllianceTree")

	if  not hasTree then
		return
	end 
	self.toNextTime = 0
    self.ui.m_titleTxt:setString(getLang("137693"))
	self.ui.m_pLabelTTF5:setString(getLang("52660613"))
	--self.ui.m_pLabelLevel
	
	return true
	
end



function TerritoryTreeV2View:registerTouch(  )
 local function touchHandle(eventType, x, y)
	 if eventType == "began" then
	   return self:onTouchBegan(x, y)
	 end
  end
  self.ui.m_layerPageIcon:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
  self.ui.m_layerPageIcon:registerScriptTouchHandler(touchHandle)
  self.ui.m_layerPageIcon:setTouchEnabled(true)
  self.ui.m_layerPageIcon:setSwallowsTouches(true)
end
function TerritoryTreeV2View:onTouchBegan( x,y )


end


function TerritoryTreeV2View:updateTreeView(tbl)
    
	self.level = tbl.level - 1
    self.state = tbl.state
	AllianceManager:call("getInstance"):call("setAllianceTreeVatality",tonumber(tbl.vatality))
	self.config = tbl
	local _config =  treeCtr:getTreeStateConfig()[tostring(self.level)]
	if not _config then
		return 
	end 

	local levelStr = treeCtr:getTreeName(tostring(self.level + 1))
	self.ui.m_pLabelLevel:setString(levelStr)

	local stateStr= treeCtr:getTreeStats(tbl.state)
	self.ui.m_pLabelStats:setString(stateStr)
      Dprint("updateTreeView")
    if   self.config.convertMark  == "1" then
		
		self.ui.m_pLabelStats:setString(getLang("52660611"))
	end 
	local statas = tonumber(tbl.state)

    if statas == 1 or  self.config.convertMark  == "1" then 
		self.ui.m_pLabelStats:setColor(cc.c3b(132,233,68))
	elseif statas == 6 then 
		self.ui.m_pLabelStats:setColor(cc.c3b(245,162,73))
	elseif statas == 8 then 
		self.ui.m_pLabelStats:setColor(cc.c3b(255,5,0))
	else 
		self.ui.m_pLabelStats:setColor(cc.c3b(255,255,255))
	end 


	self.ui.m_pLabelTV:setString(getLang("52660612",""))
    local tvWidth = self.ui.m_pLabelTV:getContentSize().width + 5

	self.ui.m_pLabelVitality:setString(tbl.vatality)
    self.ui.m_pLabelVitality:setPositionX(tvWidth)

	local sWidth = self.ui.m_pLabelVitality:getContentSize().width + 35 

    self.ui.m_pNodeDotan:setPositionX(sWidth + tvWidth )
	
	self.ui.m_pNode13:setPositionX(320 - (sWidth + tvWidth)/2)

	self.ui.m_pNodeTreePic:removeAllChildren()
	
	local pic = treeCtr:getTreePic(self.level + 1,self.state)

	if pic then 
		pic:setAnchorPoint(ccp(0.5,0.5))
		self.ui.m_pNodeTreePic:addChild(pic)
	end 
	
	
	
	self:updateBuffView(tbl.buf)

    self:updateProgressData()
end 

function TerritoryTreeV2View:updateRushTime() --刷新时间

end 

-- data.vitalityUpdateTime = tonumber(value.para1) 
-- data.vitalitySpeed =  tonumber(value.para2)
-- data.witheredTime = tonumber(value.para3)
-- data.deathTime = tonumber(value.para4)
-- data.rehabilitationTime = tonumber(value.para5)

function TerritoryTreeV2View:initProgressData()

	local _config =  treeCtr:getTreeStateConfig()[tostring(self.level)]
     

	self.dTime = _config.vitalityUpdateTime
	self.dSpeed = _config.vitalitySpeed

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo and playerInfo:call("isInAlliance") then
        local  selfId = playerInfo:call("getAllianceId")
		local  isFamousCity  = AllianceManager:call("getInstance"):call("isFamousCity",selfId)

		if isFamousCity then 
			local speed =  CCCommonUtilsForLua:call("getPropByIdGroup", "data_config",  "territory_v2_famous_city_config","k7")
			self.dSpeed = speed
		end 
    end

   
    
    

	local viewSpeed =  math.floor(tonumber(self.dSpeed ) * 3600/tonumber(self.dTime))  
    self.ui.m_pLabelSpeed:setString(getLang("52660625",viewSpeed))
	--self.ui.m_pLabelSpeed:setString(viewSpeed)
	self.healthMaxTime =   _config.healthTime

    self.toToal  = 0

    self.fallDs  = 0  
	self.deathDs  = 0  

	local  statsArr  = {"1","6","8"}
    self.progressArr = {} 
	self. prgressData = {}

	for  index = 1,#statsArr do
		local key =  statsArr[index]
	    local data = {}
		
		local time = 0
		local ds =  0
		if key == "1" then 
			time = self.healthMaxTime
			ds  = time/self.dTime* self.dSpeed
		elseif key == "6" then 	
			time = _config.witheredTime
			ds  = time/self.dTime* self.dSpeed
		elseif key == "8" then 
			time = _config.deathTime
			ds  = time/self.dTime* self.dSpeed
			--ds  = (time/self.dTime + 1)* self.dSpeed
		end 

		
		data.ds = ds
		data.time = time
		self.progressArr[key] = data
	
		self.toToal = self.toToal + ds
    end 
end 

function TerritoryTreeV2View:makeProgressData() --
	local  statsArr  = {"8","6","1"}
	for index = 1,#statsArr do
		local key =  statsArr[index]
		local data = {}
		data.state = key

		if key == "8" then 
			data.minCurr =  0 
			data.maxCurr =  self.progressArr[key].ds
		elseif key == "6" then 
			data.minCurr =  self.progressArr["8"].ds
			data.maxCurr =  self.progressArr[key].ds + data.minCurr
		elseif key == "1" then 
             
			data.minCurr =  self.progressArr["8"].ds + self.progressArr["6"].ds
			data.maxCurr =  self.progressArr[key].ds + data.minCurr
		end 
		
		self. prgressData[#self. prgressData + 1] = data
	end 
end 

function TerritoryTreeV2View:getNextTime(curr,stats,dt) --
    
	local time = 0
	if stats == "1" then 
		local ds = curr - self.prgressData[3].minCurr
		time =  math.floor(ds/(self.dSpeed))*self.dTime + dt 
	elseif stats == "6" then 
		local ds = curr - self.prgressData[2].minCurr
		time =  math.floor(ds/(self.dSpeed))*self.dTime + dt 
	--	time = dt
	elseif stats == "8" then 
		-- local ds = curr - self.prgressData[1].minCurr
		-- time =  math.floor(ds/(self.dSpeed * self.dTime))*self.dTime + dt 
		time = dt
	end 

	return time 
end 

function TerritoryTreeV2View:updateProgressData() --
	
    self:initProgressData()
    self:makeProgressData()
	self.nowSgin = -1
	self.fallDs = self.progressArr["8"].ds + self.progressArr["6"].ds
	self.deathDs = self.progressArr["8"].ds

	self.progressCurr =  self.fallDs  +   tonumber(self.config.vatality) 
	self.progressCurr  = math.max(0,self.progressCurr)
	--self.progressCurr  = math.min(self.toToal,self.progressCurr)

	local width = self.ui.m_pNodeProgress:getContentSize().width

	
    self.ui.m_statsIcon1:setPositionX(0) --彻底死亡
	self.ui.m_statsIcon4:setPositionX(width) --繁盛时间大于三天

	local dWidth = width *  self.deathDs/self.toToal
    self.ui.m_statsIcon3:setPositionX(dWidth) --繁盛时间大于三天
	
	local wWidth = width * self.fallDs/self.toToal
    self.ui.m_statsIcon2:setPositionX(wWidth) --繁盛时间大于三天
     
	self.ui.m_progress1:setVisible(false)
	self.ui.m_progress6:setVisible(false)
	self.ui.m_progress8:setVisible(false)
	self.ui.m_progress4:setVisible(false)
    
	self.nowProgress = nil 

	if self.config.convertMark  == "1" then  --康复中走其他算法

		local subnum = (tonumber(self.config.witheredTime) /self.dTime) * self.dSpeed

        subnum = math.max(0,subnum)
		if tonumber(self.config.vatality) >= 0 then 
			self.ui.m_progress8:setVisible(true)
			self.ui.m_progress4:setVisible(true)
			self.nowSgin = subnum
			local scale8 = subnum / self.toToal
			self.ui.m_progress8:setScaleX(subnum / self.toToal)

			local nowPro =  self.config.vatality +  self.fallDs  -  subnum

			local  scale = math.min(1 - scale8 ,nowPro / self.toToal)
			self.ui.m_progress4:setScaleX(scale)
			self.ui.m_progress4:setPositionX(scale8*width)
		end 
	
		 self.toNextTime  =  tonumber(self.config.witheredConvertTime) 
	else
		if self.state == treeCtr.TREE_STATE_TYPE.TREE_HEALTH then 

			self.toNextTime =  self:getNextTime(self.progressCurr,treeCtr.TREE_STATE_TYPE.TREE_HEALTH,tonumber(self.config.normalTime))  
			self.nowProgress = self.ui.m_progress1
			self.ui.m_progress1:setVisible(true)

			if self.nowProgress then 
				local  scale = math.min(1,self.progressCurr/self.toToal)
			   self.nowProgress:setScaleX(scale)
			end 
	
		elseif self.state == treeCtr.TREE_STATE_TYPE.TREE_WITHERED then  
		    self.toNextTime =  self:getNextTime(self.progressCurr,treeCtr.TREE_STATE_TYPE.TREE_WITHERED,tonumber(self.config.normalTime))  
			
			self.nowProgress = self.ui.m_progress6
			self.ui.m_progress6:setVisible(true)

			if self.nowProgress then 
				local  scale = math.min(1,self.progressCurr/self.toToal)
			   self.nowProgress:setScaleX(scale)
			end 
	
		elseif self.state == treeCtr.TREE_STATE_TYPE.TREE_DEATH then  -- 处于死亡状态 


			self.toNextTime =  self:getNextTime(self.progressCurr,treeCtr.TREE_STATE_TYPE.TREE_DEATH,tonumber(self.config.witheredTime))
			self.nowProgress = self.ui.m_progress8
			self.nowProgress:setVisible(true)
			
			local deathPro =  (tonumber(self.config.witheredTime) /self.dTime) * self.dSpeed  --当前红色的进度条
			deathPro  = deathPro < 0 and 0 or deathPro
			local  withered =  self.progressCurr -  deathPro
			if withered  > 0 then  --单纯死亡
                 
				local  scale = math.min(1,withered/self.toToal)
				self.ui.m_progress6:setScaleX(scale)
				self.ui.m_progress6:setVisible(true)
				self.ui.m_progress6:setPositionX(deathPro/self.toToal * width )
				
				if self.nowProgress then 
					self.nowSgin = deathPro 
				   local  scale = math.min(1,deathPro/self.toToal)
				   scale = math.max(0,scale)
				   self.nowProgress:setScaleX(scale)
				end 
			else 

				if self.nowProgress then 
					local  scale = math.min(1,self.progressCurr/self.toToal)
				   self.nowProgress:setScaleX(scale)
				end 

			end 
		end 
	    
		
		
	end 
	
    if not self.v_scheduleId then
		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		self:updateTime()
    end

	self:updateSign()
end 

function TerritoryTreeV2View:updateSign()
    local width = self.ui.m_pNodeProgress:getContentSize().width

	local pic = "shengmingzhhishu24.png"
    
	local nowPro = (self.nowSgin<0)  and  self.progressCurr or self.nowSgin
	if  self.config.convertMark  == "1" then 
		pic = "shengmingzhhishu25.png"
	else 
		if  self.state == treeCtr.TREE_STATE_TYPE.TREE_HEALTH then 

		elseif self.state == treeCtr.TREE_STATE_TYPE.TREE_WITHERED then  
			pic = "shengmingzhhishu23.png"
		elseif self.state == treeCtr.TREE_STATE_TYPE.TREE_DEATH then  -- 处于死亡状态 
			pic = "shengmingzhhishu25.png"
		
		end 
	end 

	
	local sf = CCLoadSprite:call("getSF", pic)
	self.ui.m_pSpriteSign:setSpriteFrame(sf)
	local  scale = math.min(1,nowPro/self.toToal)
	self.ui.m_pSpriteSign:setPositionX(width * scale)
end 
function TerritoryTreeV2View:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function TerritoryTreeV2View:updateTime(dt)

	if self.toNextTime >0 then 
		self.toNextTime = self.toNextTime -1 
         
		if self.config.convertMark   == "1" then 
			stateName = getLang("52660628")
			self.ui.m_pLabelTime:setString(getLang("52660619", format_time(self.toNextTime),stateName))
		else 
			local nextName = ""
			if  self.state == treeCtr.TREE_STATE_TYPE.TREE_HEALTH then 
				stateName = getLang("52660629")
			elseif self.state == treeCtr.TREE_STATE_TYPE.TREE_WITHERED then  
				stateName = getLang("52660630")
			elseif self.state == treeCtr.TREE_STATE_TYPE.TREE_DEATH then  -- 处于死亡状态 
				stateName = getLang("52660631")
			end 
			self.ui.m_pLabelTime:setString(getLang("52660619", format_time(self.toNextTime),stateName))
		end
		--self.ui.m_pLabelTime:setString(getLang("52660619", format_time(leftTime)),nextName)
    else 
		self:closeSchedule()
		if self.state == treeCtr.TREE_STATE_TYPE.TREE_DEATH  and self.config.convertMark ~= "1"then  -- 处于死亡状态 
		    self:call("closeSelf") --死亡倒计时结束之后 关闭ui 
		else
			treeCtr:reqTerritoryTreeDetail()
		end 
		
	end 
	


	
	
end

function TerritoryTreeV2View:updateProgress() --
      
end 

function TerritoryTreeV2View:updateBuffView(buff)
    
	local stateConfig = treeCtr:getTreeStateConfig()[tostring(self.level)]

	
	local statsIndex = (self.state== "1" ) and "5" or self.state
	statsIndex = statsIndex == "0" and  "5" or statsIndex
    local  present =  stateConfig.statsList[statsIndex]
	
	
	self.ui.m_pLabelTTF23:setString(getLang("52660614",(tonumber(present) * 100).."%"))
    
	if  tonumber(present) == 1 then 
		self.ui.m_pLabelTTF23:setColor(cc.c3b(132,233,68))
	elseif tonumber(present) == 0 then 
		self.ui.m_pLabelTTF23:setColor(cc.c3b(147,147,147))
	else 
        self.ui.m_pLabelTTF23:setColor(cc.c3b(245,162,73))
	end 
	local config = treeCtr:getBuffConfig()
	local _list = config[tostring(self.level)].buffList
	
	
	-- buff.numValue = valueArr[1]
    --         buff.id  = buffArr[1]
	self.buffList = {}
	for _,_buff in pairs(_list) do

		local tmp = {}
		tmp.name = _buff.name
		tmp.value = DataController.LuaEffectController:getEffectFormatStr(_buff.id,_buff.numValue)
		self.buffList[#self.buffList+1] = tmp
		--_buff.value = DataController.LuaEffectController:getEffectFormatStr(_buff.id,_buff.numValue) --这里要 X 百分比
	end 
	self:initBuffTableVeiw() 
end 
function TerritoryTreeV2View:refreshDetail()
	Dprint("")
end 

function TerritoryTreeV2View:requestTreeData( )
	treeCtr:reqTerritoryTreeDetail()
	AllianceManager:call("getInstance"):call("pullAllianceResource")
end 

function TerritoryTreeV2View:onEnter( )
	gNotifierCenter:listen("update_tree_view", self.updateTreeView, self) --只用与打开ui时 刷新
--	registerScriptObserver(self, self.refreshDetail, "ALLIANCE_RES_NOTITY")
	AllianceManager:call("getInstance"):call("pullAllianceResource")
	gNotifierCenter:listen("donate_tree_sucss", self.requestTreeData, self)
	treeCtr:reqTerritoryTreeDetail()
end


function TerritoryTreeV2View:onExit()

	self:closeSchedule()
	gNotifierCenter:ignore("update_tree_view", self.updateTreeView, self)
	gNotifierCenter:ignore("donate_tree_sucss", self.requestTreeData, self)
	--unregisterScriptObserver(self, "ALLIANCE_RES_NOTITY")
end


function TerritoryTreeV2View:initBuffTableVeiw(tbl)

    if not self.m_bufftableView then 
        self.m_bufftableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_bufftableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_bufftableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_bufftableView:setDelegate()
        self.m_bufftableView:registerScriptHandler(function(tab, idx) return self:buff_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_bufftableView:registerScriptHandler(function(tab, idx) return self:buff_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_bufftableView:registerScriptHandler(function(tab) return self:buff_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_pNodeList:addChild(self.m_bufftableView)
    end 
	self.m_bufftableView:reloadData()
end 

function TerritoryTreeV2View:buff_tableCellAtIndex(tabView, idx)
	if (idx >= #self.buffList) then return end
    
    local luaIndex  = idx +1 
	local buffInfo  =  self.buffList[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = TreeBuffCell:create() --默认为0
	end
	cell:updateView(buffInfo)
	return cell
end

function TerritoryTreeV2View:buff_numberOfCellsInTableView(tabView)
    local len =  #self.buffList
	return len
end


function TerritoryTreeV2View:buff_cellSizeForTable(tabView, idx)
	return 330, 36
end

function TerritoryTreeV2View:onCleanup()

 
end


function TerritoryTreeV2View:onDonate()

	local view = Drequire('game.TerritoryTtreeV2.TerritoryTreeV2DonateView'):create(self.config)
	PopupViewController:addPopupView(view)

end 
function TerritoryTreeV2View:onButtonExit()

	PopupViewController:call("removePopupView", self)
end

-------------------------------TreeBuffCell-----------------------------------------------
function TreeBuffCell:create()
	local view = TreeBuffCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TreeViewBuffCell.ccbi",0,nil,true,nil)
	if view:initNode() then return view end
end

function  TreeBuffCell:ctor()

end

function TreeBuffCell:initNode()

	return true 
end 

function TreeBuffCell:updateView(buffInfo)
     
	self.ui.m_index:setString(getLang(buffInfo.name))
	self.ui.m_value:setString(buffInfo.value)
	Dprint("buffInfo",buffInfo)
end 

return TerritoryTreeV2View
