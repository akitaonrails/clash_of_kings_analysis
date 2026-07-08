 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')

local TFCtl = require("game.TerritoryFamousCity.TerritoryFamousCityCtl").getInstance()
local treeCtr = require("game.TerritoryTtreeV2.TerritoryTreeV2Ctl").getInstance()

local  FamousBuffCell  = class("FamousBuffCell",cc.Layer) 
local  FamousResCell  = class("FamousResCell",cc.Layer)
local  FamousCityPage = class("FamousCityPage",cc.Layer)


local ccud = cc.UserDefault:getInstance()

local TerritoryFamousCityView = class("TerritoryFamousCityView", function( )
   return PopupBaseView:create()
end)

local function adaptLabel(label1, label2,offset)
	local _offset = offset or 0
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px+lblSize.width + _offset, py))
end

function TerritoryFamousCityView:create(params)
	loadCommonResource(504, true) 
	loadCommonResource(666, true) 
	loadCommonResource(3, true) 
	CCLoadSprite:call("loadDynamicResourceByName", "alliance_famous_city_face")
	CCLoadSprite:call("loadDynamicResourceByName", "alliance_tree_v2_face")
	local view = TerritoryFamousCityView.new()
	Drequire("game.TerritoryFamousCity.TerritoryFamousCityView_ui"):create(view, 0)

	if view:initNode(params) then return view end
end
 
function  TerritoryFamousCityView:ctor()

end

function TerritoryFamousCityView:initNode(params) 

	 self.pointId = params.pointId
     self.ui.m_titleTxt:setString(getLang("52660651"))
	-- self.ui.m_pLabelTTF5:setString(getLang("52660613"))
	-- --self.ui.m_pLabelLevel
	 
	self.ui.m_btnLbl1:setString(getLang("52660656"))
	self.ui.m_btnLbl2:setString(getLang("52660657"))
	self.ui.m_pLabelTTF23:setString(getLang("52660661"))
	self.tableIndex = 0
    
	self.ui.m_pMarqueeS1:setString(getLang("52660653"))
	self.ui.m_pMarqueeS2:setString(getLang("52660654"))
	self.ui.m_pMarqueeS3:setString(getLang("52660655"))
	self.ui.m_pMarquee31:setString(getLang("52660652"))
	

 	self:initPutTxet()
    
	self.mFamousCityList = AllianceManager:call("getInstance"):call("getAllFamousCityForLua")
	self:updateTable(self.tableIndex)
	
	self:updateBuffTableVeiw()


	self.numberOfPeople = #self.mFamousCityList 
	self.numberOfPeopleMax =  TFCtl:getDataConfig("k1")
    
	local viewNum =  self.numberOfPeopleMax - self.numberOfPeople
	self.ui.m_pLabelNum:setString(getLang("52660660",viewNum,self.numberOfPeopleMax))
	--self:initTable()
    self.isEnoughtNum =  (viewNum ~= 0) 

	self:updateCityTableView()

	self:initFamousRule()
	return true
	
end

-- <ItemSpec id="54096601" tap="1" pic="54062003|54062004|54062005;" title="52247101" />
-- <ItemSpec id="54096602" tap="1" pic="54062001|54062002;54062003|54062004|54062005" title="52247103" />
-- <ItemSpec id="54096603" tap="1" pic="54062001|54062002;" title="52247097" />
-- <ItemSpec id="54096604" tap="1" pic="54062001|54062002;" title="52247099" />
-- <ItemSpec id="54096605" tap="1" pic="54062001|54062002;54062003|54062004|54062005" title="52247101" />

function TerritoryFamousCityView:initFamousRule()
	
    local PicDesTableView = Drequire("game.common.PicDesTableView")
	local raidId =  CCCommonUtilsForLua:call("getPropByIdGroup","pic_des_group", "54072001", "desGoup")

	local group = {
		data = raidId,
		size = cc.size(self.ui.m_pNodeInfo:getContentSize().width , 1000),   
		cellSize =cc.size(600,200),
		isViewLine = true
	}
	local tableView = PicDesTableView:new(group)
	local size = tableView:getContentSize()
	-- tableView:setContentSize(width)
	--tableView:setPositionY(size.height - 1000 )
	 self.ui.m_pScrollViewRule = tolua.cast(self.ui.m_pScrollViewRule, "cc.ScrollView")
	 self.ui.m_pScrollViewRule:setContentSize(cc.size(size.width,1000))
	 local viewSize = self.ui.m_pScrollViewRule:getViewSize()
	 local offset = 1000
	 self.ui.m_pScrollViewRule:setContentOffset(ccp(0, viewSize.height - offset ))
	 self.ui.m_pScrollViewRule:addChild(tableView)
	--tableView:setPositionY()

	-- self.ui.m_pNodeInfo 
end 

function TerritoryFamousCityView:onTipBtnClick()
	FaqHelper:call("getInstance"):call("showSingleFAQ", "45334")
end 
function TerritoryFamousCityView:initFamousResTable()
    

	local str = TFCtl:getDataConfig("k5")
	
	self.resList ,self.isResOk = TFCtl:getBaseMaterialList(str)

	self:initResTableVeiw()

    self.ui.m_pScrollView:setContentSize(cc.size(640,600))
	self.ui.m_pControlButton21:setEnabled(self.isResOk and self.isOk1 and self.isEnoughtNum)
	
end 

function TerritoryFamousCityView:updateCityTableView()
     
	self.famousCityTab = {}
	
	local famousCityId  = "0"
	--baseCity.famousCityId = "0"
	self.famousCityTab[#self.famousCityTab+1] = famousCityId
	

	for _ ,value in pairs(self.mFamousCityList) do
		-- body
		self.famousCityTab[#self.famousCityTab+1] = value
	--	local dic  = AllianceManager:call("getInstance"):call("getFamousCityInfo",value)
	end

	self.m_curIndex = 1
	self.m_pageNumMax =  #self.famousCityTab
	self:createBookTableView()
end 

function TerritoryFamousCityView:createBookTableView()
	self.m_cellCount = #self.famousCityTab
	self.m_tableViewSize = self.ui.m_pNodeTableView:getContentSize()

	if self.m_tableView then
		self.m_tableView:removeFromParent()
		self.m_tableView = nil
	end

	local function createFunc(index)
		return FamousCityPage:create(self.famousCityTab[index + 1])
	end

	local function refreshFunc(cell, index)
		cell:refresh(self.famousCityTab[index + 1])
	end

	local function cellMoveEvent(cell, index)
		self.m_curIndex = index + 1
		self:refresh()
	end

	self.m_tableView = Drequire("game.utility.TableViewPage").new({
		size          = self.m_tableViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		cellNum       = self.m_cellCount,
		cellSize      = self.m_tableViewSize
	})

	self.ui.m_pNodeTableView:addChild(self.m_tableView)
--	self.m_tableView:setPosition(ccp(0,0))
	
	--self:moveCellToIndex(self.m_curIndex)
end

function TerritoryFamousCityView:moveCellToIndex(index, showAciton)
	self:refresh()
	if self.m_tableView then
		if showAciton and showAciton == true then
			self.m_tableView:moveNextCell(index - 1, false)
		else
			self.m_tableView:moveNextCell(index - 1, true)
		end
	end
end

function TerritoryFamousCityView:refresh()

	self.ui.m_pNodeBuff:setVisible(false)
	self.ui.m_pNodeGood:setVisible(false)

	if self.m_curIndex == 1 then
		self.ui.m_btnLeft:setVisible(false)
		self.ui.m_btnRight:setVisible(true)
		
		self.ui.m_pNodeBuff:setVisible(true)
		self.ui.m_pNodeGood:setVisible(true)
	elseif self.m_curIndex == self.m_cellCount then
		self.ui.m_btnLeft:setVisible(true)
		self.ui.m_btnRight:setVisible(false)

	else
		self.ui.m_btnLeft:setVisible(true)
		self.ui.m_btnRight:setVisible(true)
	end
	
end

function TerritoryFamousCityView:onBtnLeft(pSender) --申请

	if self.m_curIndex <= 1 then
		return
	end
	if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
	self.m_curIndex = self.m_curIndex - 1
	self:moveCellToIndex(self.m_curIndex, true)

end 

function TerritoryFamousCityView:onBtnRight(pSender) --申请

	if self.m_curIndex >= self.m_cellCount then
		return
	end
	if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
	self.m_curIndex = self.m_curIndex + 1
	self:moveCellToIndex(self.m_curIndex, true)

end 

function TerritoryFamousCityView:onApply() --申请
	-- local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	-- local selfTerritoryId = playerInfo:call("getAllianceId")
	TFCtl:reqTerritoryFamousCity(self.pointId)
end 
function TerritoryFamousCityView:initPutTxet()
      

    local tagTreeLevel = tonumber(TFCtl:getDataConfig("k2") or 2)  + 1
	local tagTreeStats =   TFCtl:getDataConfig("k3") or "1"
	tagTreeStats = (tagTreeStats == "5") and "1" or tagTreeStats
	self.isOk1 = false

	 local hasTree = AllianceManager:call("getInstance"):call("getHaveAllianceTree")
    
     if hasTree then 
	 	local treeLv =  AllianceManager:call("getInstance"):call("getAllianceTreeLevel")
		local treeSt =  AllianceManager:call("getInstance"):call("getAllianceTreeState")
       
		if  treeLv >=tagTreeLevel and tonumber(tagTreeStats) ==  treeSt then 
			self.isOk1 = true

		else 
			if  treeLv < tagTreeLevel then 
				self.ui.m_pLabelTTF17:setColor(cc.c3b(255,0,0))
			end 

			if  tonumber(tagTreeStats) ~=  treeSt then 
				self.ui.m_pLabelTTF18:setColor(cc.c3b(255,0,0))
			end 
		end 
     else 
		self.ui.m_pLabelTTF18:setColor(cc.c3b(255,0,0))
		self.ui.m_pLabelTTF17:setColor(cc.c3b(255,0,0))
     end 
     

	 self.ui.m_pLabelTTF15:setString(getLang("52660658")..":")
	 self.ui.m_pLabelTTF16:setString(getLang("52660659")..":")

	 self.ui.m_pLabelTTF17:setString(treeCtr:getTreeName(tostring(tagTreeLevel)))
	 self.ui.m_pLabelTTF18:setString(treeCtr:getTreeStats(tagTreeStats))
	 
	adaptLabel(self.ui.m_pLabelTTF15, self.ui.m_pLabelTTF17,5)
	adaptLabel(self.ui.m_pLabelTTF16, self.ui.m_pLabelTTF18,5)

end 



function TerritoryFamousCityView:updateTable(tableIndex)
    self.ui.m_btnTab_1:setEnabled(not (tableIndex == 0))
	self.ui.m_btnTab_2:setEnabled(not (tableIndex == 1))
	
	
	self.ui.m_pNodePut:setVisible((tableIndex == 0))
	self.ui.m_pNodeRule:setVisible((tableIndex == 1))
	
	self.ui.m_btnLbl1:setColor(((tableIndex == 0)) and cc.c3b(239,220,163) or cc.c3b(190,192,195))
	self.ui.m_btnLbl2:setColor(((tableIndex == 1)) and cc.c3b(239,220,163) or cc.c3b(190,192,195))

     
end 



function TerritoryFamousCityView:onClickBtn1()
	self.tableIndex = 0
	self:updateTable(self.tableIndex)
end 

function TerritoryFamousCityView:onClickBtn2()
	self.tableIndex = 1
	self:updateTable(self.tableIndex)
end 

function TerritoryFamousCityView:registerTouch(  )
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

function TerritoryFamousCityView:onTouchBegan( x,y )


end


function TerritoryFamousCityView:onCloseBtnClick()
	self:call("closeSelf")
end

function TerritoryFamousCityView:updateFamousTable( )
	self:initFamousResTable()
end 
function TerritoryFamousCityView:onEnter( )
	gNotifierCenter:listen("FamousCityViewClose", self.onCloseBtnClick, self)
	gNotifierCenter:listen("TerritoryFamousCitySuccess", self.onCloseBtnClick, self)
	
	registerScriptObserver(self, self.updateFamousTable, "ALLIANCE_RES_NOTITY")
	AllianceManager:call("getInstance"):call("pullAllianceResource")
-- 	gNotifierCenter:listen("update_tree_view", self.updateTreeView, self) --只用与打开ui时 刷新
	
-- 	AllianceManager:call("getInstance"):call("pullAllianceResource")
-- 	gNotifierCenter:listen("donate_tree_sucss", self.requestTreeData, self)
-- 	treeCtr:reqTerritoryTreeDetail()
end


function TerritoryFamousCityView:onExit()
     
	gNotifierCenter:ignore("FamousCityViewClose", self.onCloseBtnClick, self)
	gNotifierCenter:ignore("TerritoryFamousCitySuccess", self.onCloseBtnClick, self)
	unregisterScriptObserver(self, "ALLIANCE_RES_NOTITY")
	-- self:closeSchedule()
	-- gNotifierCenter:ignore("update_tree_view", self.updateTreeView, self)
	-- gNotifierCenter:ignore("donate_tree_sucss", self.requestTreeData, self)
	--unregisterScriptObserver(self, "ALLIANCE_RES_NOTITY")
end

function TerritoryFamousCityView:updateBuffTableVeiw(tbl)
	--self.buffList = {}
	self.buffList =  TFCtl:getBuffConfig()
    
	local isView =  ccud:getBoolForKey("TerritoryFamousCity_OpenBuff_View",false)
   
	self:initBuffTableVeiw()
	self.ui.m_pSpriteOpen:setVisible (not isView)
	self.ui.m_pSpriteClose:setVisible(isView)
	self.ui.m_pNodeBuffList:setVisible(isView)
	Dprint("")
end 

function TerritoryFamousCityView:onBuffOpen(tbl)

	local isView = ccud:getBoolForKey("TerritoryFamousCity_OpenBuff_View",false)
	isView = (not isView)
    
	self.ui.m_pSpriteOpen:setVisible (not isView)
	self.ui.m_pSpriteClose:setVisible(isView)
	self.ui.m_pNodeBuffList:setVisible(isView)
	ccud:setBoolForKey("TerritoryFamousCity_OpenBuff_View",isView)
	ccud:flush()

end 
function TerritoryFamousCityView:initBuffTableVeiw(tbl)

    if not self.m_bufftableView then 
        self.m_bufftableView = cc.TableView:create(self.ui.m_pNodeBuffList:getContentSize())
        self.m_bufftableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_bufftableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_bufftableView:setDelegate()
        self.m_bufftableView:registerScriptHandler(function(tab, idx) return self:buff_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_bufftableView:registerScriptHandler(function(tab, idx) return self:buff_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_bufftableView:registerScriptHandler(function(tab) return self:buff_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_pNodeBuffList:addChild(self.m_bufftableView)
    end 
	self.m_bufftableView:reloadData()
end 

function TerritoryFamousCityView:buff_tableCellAtIndex(tabView, idx)
	if (idx >= #self.buffList) then return end
    
    local luaIndex  = idx +1 
	local buffInfo  =  self.buffList[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = FamousBuffCell:create() --默认为0
	end
	cell:updateView(buffInfo)
	return cell
end

function TerritoryFamousCityView:buff_numberOfCellsInTableView(tabView)
    local len =  #self.buffList
	return len
end


function TerritoryFamousCityView:buff_cellSizeForTable(tabView, idx)
	return 240, 36
end


function TerritoryFamousCityView:initResTableVeiw(tbl)
     
	local  list_node = self.ui.m_pNodeList
    if not self.m_restableView then 
        self.m_restableView = cc.TableView:create(list_node:getContentSize())
        self.m_restableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_restableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_restableView:setDelegate()
        self.m_restableView:registerScriptHandler(function(tab, idx) return self:res_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_restableView:registerScriptHandler(function(tab, idx) return self:res_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_restableView:registerScriptHandler(function(tab) return self:res_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_restableView:setTouchEnabled(false)
        list_node:addChild(self.m_restableView)
    end 
	self.m_restableView:reloadData()
end 

function TerritoryFamousCityView:res_tableCellAtIndex(tabView, idx)
	if (idx >= #self.resList) then return end
    
    local luaIndex  = idx +1 
	local resInfo  =  self.resList[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = FamousResCell:create() --默认为0
	end
	cell:updateView(resInfo)
	return cell
end

function TerritoryFamousCityView:res_numberOfCellsInTableView(tabView)
	return #self.resList
end

function TerritoryFamousCityView:res_cellSizeForTable(tabView, idx)
	return 620,70
end

function TerritoryFamousCityView:onCleanup()

 
end


function TerritoryFamousCityView:onDonate()

	local view = Drequire('game.TerritoryTtreeV2.TerritoryTreeV2DonateView'):create(self.config)
	PopupViewController:addPopupView(view)

end 
function TerritoryFamousCityView:onButtonExit()

	PopupViewController:call("removePopupView", self)
end

-------------------------------FamousBuffCell-----------------------------------------------
function FamousBuffCell:create()
	local view = FamousBuffCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FamousBuffCell.ccbi",0,nil,true,nil)
	if view:initNode() then return view end
end

function  FamousBuffCell:ctor()

end

function FamousBuffCell:initNode()

	return true 
end 

function FamousBuffCell:updateView(buffInfo)
     
	self.ui.m_index:setString(getLang(buffInfo.name))
	self.ui.m_value:setString(buffInfo.value)

end 


----------------------------FamousResCell----------------------------------------
function FamousResCell:create()
	local view = FamousResCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FamousResCell.ccbi",0,nil,true,nil)
	if view:initNode() then return view end
end

function  FamousResCell:ctor()

end

function FamousResCell:initNode()
	return true
end 

function FamousResCell:updateView(resInfo)
     
	local resIcon = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(resInfo.type))
	local sp = CCLoadSprite:createSprite(resIcon,CCLoadSpriteType)
	CCCommonUtilsForLua:call("setSpriteMaxSize", sp, 56, true)

	self.ui.m_iconNode:removeAllChildren()
	self.ui.m_iconNode:addChild(sp)

	self.ui.m_okS:setVisible(resInfo.enought)
	self.ui.m_noS:setVisible(not resInfo.enought)

	self.ui.m_neednum:setString("/"..CC_ITOA_K(tonumber(resInfo.limit)))
	self.ui.m_numshow:setString(CC_ITOA_K(resInfo.currency))

	if resInfo.enought then 
		self.ui.m_numshow:setColor(ccc3(165, 154, 111))
		self.ui.m_neednum:setColor(ccc3(165, 154, 111))
	else 
		self.ui.m_numshow:setColor(ccc3(138, 138, 137))
		self.ui.m_neednum:setColor(ccc3(138, 138, 137))
	end 
	adaptLabel(self.ui.m_numshow,self.ui.m_neednum)
end 


----------------------------FamousResCell----------------------------------------
function FamousCityPage:create(famousCityId)
	local view = FamousCityPage.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FamousCityTableCell.ccbi",0,nil,true,{"onButtonGo"})
	if view:initNode(famousCityId) then return view end
end

function  FamousCityPage:ctor()

end
function FamousCityPage:refresh(famousCityId)
	if famousCityId == "0" then  --这个是默认页签
		self.ui.m_pNodeInfo:setVisible(false)
		self.ui.m_pNodePic:setVisible(false)
		self.ui.m_pNodeBG:setVisible(true)
	 else  
		 self.ui.m_pNodeInfo:setVisible(true)
		 self.ui.m_pNodePic:setVisible(true)
		 self.ui.m_pNodeBG:setVisible(false)
		 local dic = AllianceManager:call("getInstance"):call("getFamousCityInfo",famousCityId)
		 self.config =  dictToLuaTable(dic)
		 
		 self.ui.m_pLabel:setString(self.config.mAllinaceName)
		 dump(self.config)
         
	
		 local name = self.config.mCustomName == "" and getLang("115312",1) or self.config.mCustomName
		 self.ui.m_pLabelName:setString(name)

		 local point = WorldController:call("getPointByIndex", tonumber(self.config.mPointId))
		 local pos = string.format("(X:%d,Y:%d)", point.x, point.y)
		 self.ui.m_pLabelPos:setString(pos)
	 end 
end 
function FamousCityPage:initNode(famousCityId)
     
	self:refresh(famousCityId)
	
	return true
end 

function FamousCityPage:onButtonGo()

	gNotifierCenter:trigger("FamousCityViewClose")

	local point = WorldController:call("getPointByIndex", tonumber(self.config.mPointId))
	WorldMapView:call("gotoTilePoint", point)
end 
return TerritoryFamousCityView