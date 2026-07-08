

local AbyssWarBattleReport = class("AbyssWarBattleReport", function( )
	return PopupBaseView:create()
end)


local AbyssWarBattleReportTittleCell = class("AbyssWarBattleReportTittleCell",cc.Layer)
local AbyssWarBattleReportCell = class("AbyssWarBattleReportCell",cc.Layer)
local AbyssWarArmsCell = class("AbyssWarArmsCell",cc.Layer)
function AbyssWarBattleReport:create()

	
    local view = AbyssWarBattleReport.new()
    Drequire("game.AbyssWar.AbyssWarBattleReport_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function AbyssWarBattleReport:ctor()
  
 
end



--miniMap
function AbyssWarBattleReport:initView()
     
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_body")
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_head")

	self.ui.m_labelTitle:setString(getLang("140375"))
	self.selectId = 1 
    self:updateTittleArr()
	self.ui.m_pLabelNoData:setVisible(false)
    return true
end

function AbyssWarBattleReport:getCurrIndex()
	
	for  index  = 1,#self.tittleArray do
		if self.tittleArray[index].level_group == AbyssWarController:getInstance().currAreadId then
			self.selectId = index
		end
	end
end 

function AbyssWarBattleReport:updateTittleArr()
	self.tittleArray = {}
    
	local mapConfig = AbyssWarController:getInstance():getAbyssWarModle():getAbyssWarMapConfig()
	for index, value in pairs(mapConfig) do

		if value.is_open == 1 then
			local data = {}
			data.name = value.name
			data.level_group = value.level_group
			table.insert(self.tittleArray, data)
		end 
    end

	self:getCurrIndex()

	self:initTittleTable()
	self:initReportTable()

	local  cellCenterX =   (self.selectId -1 + 0.5) * 260 -320
	 self.m_tableView:setContentOffset(cc.p(-cellCenterX,0))
end 
function AbyssWarBattleReport:initTittleTable()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeTableList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeTableList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 




function AbyssWarBattleReport:updateReportView()
	-- body
	 local data = self.tittleArray[self.selectId]
	 AbyssWarController:getInstance():requestFightLog(data.level_group,1)
end

function AbyssWarBattleReport:cellSizeForTable(tab, idx)

	return 260,63
end 
function AbyssWarBattleReport:numberOfCellsInTableView(tab)
	return #self.tittleArray
end 
function AbyssWarBattleReport:tableCellAtIndex(tab, idx)

	if idx >= #self.tittleArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.tittleArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		
		local callback = function(index)
			 if (index) == self.selectId then
                -- body
                return 
            end
            local cell =  self.m_tableView:cellAtIndex(self.selectId - 1)
            if cell then
                -- body
                cell:updateSelect(false) 
            end
            self.selectId = index
			self:updateReportView()
		end

		cell = AbyssWarBattleReportTittleCell:create(callback) --默认为0
	end

	cell:refreshCell(itemData,luaIndex,self.selectId == luaIndex)

	return cell

end 


function AbyssWarBattleReport:initReportTable()

    if not self.m_tableReportView then 
        self.m_tableReportView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableReportView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableReportView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableReportView:setDelegate()
        self.m_tableReportView:registerScriptHandler(function(tab, idx) return self:report_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableReportView:registerScriptHandler(function(tab, idx) return self:report_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableReportView:registerScriptHandler(function(tab) return self:report_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeList:addChild(self.m_tableReportView)
    end 
	
end 

function AbyssWarBattleReport:report_cellSizeForTable(tab, idx)

	return 615,231
end 
function AbyssWarBattleReport:report_numberOfCellsInTableView(tab)
	return #self.reportArray
end 
function AbyssWarBattleReport:report_tableCellAtIndex(tab, idx)

	if idx >= #self.reportArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.reportArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = AbyssWarBattleReportCell:create(callback) --默认为0
	end

	cell:refreshCell(itemData)

	return cell

end 

function AbyssWarBattleReport:updateReportList(tbl)
    self.reportArray = tbl.logs or {}
	self.m_tableReportView:reloadData()
	self.ui.m_pLabelNoData:setVisible(#self.reportArray == 0)
end 
function AbyssWarBattleReport:onEnter()
	gNotifierCenter:listen("AbyssWar_log", self.updateReportList, self)
	self:updateReportView()
end 

function AbyssWarBattleReport:onExit()
	 gNotifierCenter:ignore("AbyssWar_log", self.updateReportList, self)
end 



function AbyssWarBattleReport:onClickBtnBack()
   
    self:closeSelf() 
	-- PopupViewController:call("goBackPopupView")
 
end


function AbyssWarBattleReportTittleCell:create(callback)
	  
    local view = AbyssWarBattleReportTittleCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarBattleReportTittleCell.ccbi",0,nil,true,nil)
	if view:initView(callback) then
		return  view
	end 
	
	return nil 
end  

function AbyssWarBattleReportTittleCell:initView(callback)

	self.callback = callback
    
	 local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	
	return true 
end 

function AbyssWarBattleReportTittleCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.m_pNodetouch, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function AbyssWarBattleReportTittleCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    
    if self.callback then
        self.callback(self.index)
    end
    self:updateSelect(true)
end



function AbyssWarBattleReportTittleCell:refreshCell(params,idx,isSelect)
   
	self.index = idx
    self:updateSelect(isSelect)
   	self.ui.m_pMarqueeName:setString(getLang(params.name))
	self.ui.m_pMarqueeUName:setString(getLang(params.name))
end 

function AbyssWarBattleReportTittleCell:updateSelect(isView)
   self.ui.m_pNodeUnSelect:setVisible(not isView)
   self.ui.m_pNodeSelect:setVisible(isView)
end 




function AbyssWarBattleReportCell:create(callback)
	  
    local view = AbyssWarBattleReportCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarBattleReportCell.ccbi",0,nil,true,nil)
	if view:initView(callback) then
		return  view
	end 
	
	return nil 
end  

function AbyssWarBattleReportCell:initView(callback)

	self.callback = callback
    
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	
	self.ui.m_pNodePArms:setZOrder(1000)
	self.ui.m_pNodeEArms:setZOrder(1000)

	return true 
end 

function AbyssWarBattleReportCell:refreshCell(params)

	self.configData = params

    local name = AbyssWarController:getInstance():getPointName(tonumber(params.index))
    self.ui.m_pLabelName:setString(name)
 	self.ui.m_pLabelTime:setString(utils.foramtInstantTime(tonumber(params.battleTime / 1000)))
   	self.ui.m_pLabelPPower:setString(CC_CMDITOA(tonumber(params.currentPower)))
	self.ui.m_pLabelEPower:setString(CC_CMDITOA(tonumber(params.enemyPower)))
    
    self.ui.m_pSpriteEnemyPower:setPositionX(-self.ui.m_pLabelEPower:getContentSize().width - 5)
	
	local bgName = params.result == "1" and "AbyssWar_zhanbao_shibai.png" or "AbyssWar_zhanbao_shengli.png"
    local sf =  CCLoadSprite:call("getSF", bgName)
	if sf then
		self.ui.m_pSpriteResult:setSpriteFrame(sf)
	end
	 
	self.ui.m_pLabelPName:setString(self:getPlayerName())
	self.ui.m_pLabelEName:setString(self:getEnemyName())
    
	self:setHeadArr()

	self:setHeadView(self.myArr,self.ui.m_pNodePHead,1,true)
	self:setHeadView(self.enemyArr,self.ui.m_pNodeEHead,2,false)
end 

function AbyssWarBattleReportCell:getPlayerName()

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local name = playerInfo:getProperty("name")
	local allianceInfo = playerInfo:getProperty("allianceInfo")	
	if nil == allianceInfo then
		return name
	end
	
    local shortName = allianceInfo:getProperty("shortName")

	if shortName == "" then
		return name
	end
	return getLang("571507",shortName,"  "..name)
	--"[" .. shortName .. ")" .. name
end 
local cellWidth = 75

function AbyssWarBattleReportCell:setHeadArr()

    function  getArr(str)
		 local  m_arr = {}
         local arr =  string.split(str,"|")
		 for k,v in pairs(arr) do
			 local arr1 = string.split(v,",")
			 table.insert(m_arr,{soldier = arr1[1],weight = tonumber(arr1[2])/100})
		 end
         
		 table.sort(m_arr,function(a,b) return a.weight > b.weight end)
		 return m_arr
    end

      self.myArr = getArr(self.configData.myFormation)
	  self.enemyArr = getArr(self.configData.enemyFormation)
end 
 
function AbyssWarBattleReportCell:setHeadView(arr,node,dic,isPlayer)
	local index = math.min(#arr,3)
    local myArr = {}
	for i = 1,index do
		table.insert(myArr,arr[i].soldier)
	end

	self:setHead(node,myArr,dic,isPlayer)
end 
function AbyssWarBattleReportCell:setHead(node,arr,dic,isPlayer)
    
	local dsx =  dic == 1 and  cellWidth or  -cellWidth  
	node:removeAllChildren()

	local callback = function(isPlayer)
		 
		 

		local data = isPlayer and self.myArr or self.enemyArr
		local node = isPlayer and self.ui.m_pNodePArms or self.ui.m_pNodeEArms
		

		self.armsView = Drequire("game.AbyssWar.AbyssWarArmysView"):create(data)
		if not isPlayer then 
			self.armsView:setPositionX(-self.armsView:getContentSize().width)
		end 
   		node:addChild(self.armsView)
	end
	for i = 1,#arr do
		local head = AbyssWarArmsCell:create(isPlayer,callback)
		head:setScale(0.8)
		head:refreshCell(arr[i])
		head:setPositionX(dsx * (i - 1))
		node:addChild(head)
	end
end 


function AbyssWarBattleReportCell:getEnemyName()
 --self.configData
	local pointData = AbyssWarController:getInstance():getPointInfo(self.configData.level_group,self.configData.index,self.configData.type)
	--"[" .. shortName .. ")" .. name
	if pointData == nil then
        return ""
    end

	return  getLang(pointData.enemy_name) 
end 

function AbyssWarBattleReportCell:onTouchBegan(x, y) 
    
	self.m_touchPoint = ccp(x, y)	
	-- if (isTouchInside(self.ui.m_pNodetouch, x, y)) then
	-- 	self.m_touchPoint = ccp(x, y)	
	-- 	return true
	-- end

    return false
end 


function AbyssWarBattleReportCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    
  
end


function AbyssWarArmsCell:create(isPlayer,callback)
	  
    local view = AbyssWarArmsCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarArmsCell.ccbi",0,nil,true,nil)
	if view:initView(isPlayer,callback) then
		return  view
	end 
	
	return nil 
end  

function AbyssWarArmsCell:initView(isPlayer,callback)
    
	self.isPlayer = isPlayer
	self.callback = callback

	    
	 local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	return true     
end 

function AbyssWarArmsCell:refreshCell(soldier)

	self.m_soldierId = soldier
	--local name = CCCommonUtilsForLua:call("getNameById", self.m_soldierId)
    local picName = ArmyController:call("getInstance"):call("getArmyIconById", self.m_soldierId)
    
    self.ui.m_picNode:removeAllChildren()
    
    self.m_iconPath = picName

    local star = ArmyController:call("getInstance"):call("getStarlvById", self.m_soldierId)
    local pic = SoldierIconCell:call("create", picName, 110, self.m_soldierId, true, star)

    self.ui.m_picNode:addChild(pic)
    pic:setPositionY(-10)

    self.ui.m_levelNode:removeAllChildren()
    local num1 = CCCommonUtilsForLua:getPropByIdGroup("arms", self.m_soldierId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
    self.ui.m_levelNode:addChild(pic1)
    
	self.ui.m_pLabelPer:setVisible(false)
	
end 

function AbyssWarArmsCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.m_headTouchNode, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function AbyssWarArmsCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    
    if self.callback then
        self.callback(self.isPlayer)
    end
   
end



return AbyssWarBattleReport