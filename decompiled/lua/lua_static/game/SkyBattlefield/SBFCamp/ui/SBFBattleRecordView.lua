--天空战场 战斗记录
local SBFBattleRecordView = class("SBFBattleRecordView", function( )
	return PopupBaseView:create()
end)
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

local SBFCampRecordCell = class("SBFCampRecordCell", cc.TableViewCell)

function SBFCampRecordCell:create(listNode)
  local cell = SBFCampRecordCell.new(listNode)
  Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampRecordCell_ui"):create(cell, 0)
  return cell
end

function SBFCampRecordCell:ctor()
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

end

function SBFCampRecordCell:refreshCell(data)
  self.m_data = data
  self.ui.m_desNode:removeAllChildren()
  local campName = ""
  local toCampName = ""
  local camp = SkyBattlefieldController:getCampById(data.campId)
  if camp then
	  campName = SBFCampCtrl.getInstance():getCampName(camp,camp.angleType)
  end
  local to_camp = SkyBattlefieldController:getCampById(data.toCampID)
  if to_camp then
	  toCampName = SBFCampCtrl.getInstance():getCampName(to_camp,to_camp.angleType)
  end
  local height = 0
  local pos = WorldController:call("getPointByIndex", tonumber(data.pointId))  
  local pos_str = "("..pos.x..","..pos.y..")"
  local time =  os.date("!%H:%M:%S",tonumber(data.createTime)/1000).."  "..getLang(data.dialog,campName,toCampName,pos_str,data.eventParam)
  local anchor = ccp(0, 0.5)
  --time = "52661270=阵营{1}的据点A<c 59eda5ff><h{2}@1><c ffffffff>建筑值低于{3}%"
  --local hyperText = "<s 20><c 16882bff><h " .. getLang("153594") .. "@1>"
  local showText = string.format("<s 18><c 00ff00ff><h%s@1>", getLang("9461795"))
  time = "<s18>"..time
  local pLabel = IFHyperlinkText:call("create", time, cc.size(500,100), false)

  pLabel:setAnchorPoint(anchor)
  

  self.ui.m_desNode:addChild(pLabel)

  local function onRegisterHyper() self:onClickCondition() end
  local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
  pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)

  pLabel:setPosition(0,35)

end

function SBFCampRecordCell:onClickCondition()
	local pos = WorldController:call("getPointByIndex", tonumber(self.m_data.pointId))   WorldMapView:call("gotoTilePoint", pos)
	WorldMapView:call("gotoTilePoint", pos)
	PopupViewController:call("forceClearAll", true)
  
end

function SBFCampRecordCell:onEnter()
 
end

function SBFCampRecordCell:onExit()

end

function SBFCampRecordCell:onTouchBegan(x, y)
  
end

function SBFCampRecordCell:onTouchEnded(x, y)
  if isTouchInside(self.ui.m_cardSp, x, y) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
	  
  end
end


function  SBFBattleRecordView:ctor()
  
end

function SBFBattleRecordView:create(baseConfig,tag)
  local view = SBFBattleRecordView.new()
  Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleRecordView_ui"):create(view, 0)
  if view:initNode(baseConfig,tag) then return view end
end

function SBFBattleRecordView:initNode(baseConfig,tag) 
  self:registerTouchFuncs()
  self.ui.m_Title:setString(getLang("52661264"))
  self.ui.txt_check:setString(getLang("52661253"))
  self.m_fightRecordArr = {}
  self.m_allFightRecordArr = {}
  --self.m_scrollView = cc.ScrollView:create()
  self.viewSize = self.ui.m_listNode:getContentSize()
  -- self.m_scrollView:setViewSize(self.viewSize)
  -- self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
  -- self.m_scrollView:ignoreAnchorPointForPosition(true)
  -- self.m_scrollView:setClippingToBounds(true)
  -- self.m_scrollView:setBounceable(true)
  -- self.ui.m_listNode:addChild(self.m_scrollView) 
  SBFCampCtrl.getInstance():reqSkyBattleRecord()
  if SBFCampCtrl.getInstance().m_subFSM ~= SkyStageType.SKY_WAR then
	  self.ui.m_emptTips:setString(getLang("52661301"))
  end
  local delegate = {}
  delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
  delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
  delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
  delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

  self.ui.m_listNode:removeAllChildren()
  local size = self.ui.m_listNode:getContentSize()
  self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
  self.m_tableView:setDelegate(delegate)
  self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
  self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
  self.m_tableView:reloadData()
  self.ui.m_listNode:addChild(self.m_tableView)

  return true
end

function SBFBattleRecordView:gridAtIndex(tab, idx)
  local luaIdx = idx + 1
  if luaIdx > #self.m_fightRecordArr then return end
  
  local cell = tab:dequeueGrid()
  if not cell then 
	  cell = SBFCampRecordCell:create() 
  end
 
  cell:refreshCell(self.m_fightRecordArr[luaIdx])
  return cell
end

function SBFBattleRecordView:numberOfCellsInTableView()
  -- cclog("ChristmasWishesPreview:numberOfCellsInTableView %s",#self.m_data)
  return #self.m_fightRecordArr
end

function SBFBattleRecordView:numberOfGridsInCell()
  return 1
end

function SBFBattleRecordView:gridSizeForTable()
  return 400, 80
end

function SBFBattleRecordView:onClickBtnClose( )
  PopupViewController:call("removePopupView", self)
end


function SBFBattleRecordView:onSwitchBtnClick()
    self.ui.m_selectSpr:setVisible(not self.ui.m_selectSpr:isVisible())
    if self.ui.m_selectSpr:isVisible() == true then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local battlefieldCampId = playerInfo:getProperty("battlefieldCampId")
		local arr = {}
		for key, v in pairs(self.m_allFightRecordArr) do
			if battlefieldCampId == tonumber(v.campId) or battlefieldCampId == tonumber(v.toCampID) then
				table.insert(arr,v)
			end
		end
		self:refreshData(arr)
	else
		self:refreshData(self.m_allFightRecordArr)
    end
end


function SBFBattleRecordView:updateBattleRecord(tbl)
  
  if table.isNilOrEmpty(tbl.fightRecordArr) then
	  return 
  end
 
  self.m_allFightRecordArr = tbl.fightRecordArr
  self:refreshData(tbl.fightRecordArr)
end

function SBFBattleRecordView:refreshData(fightRecordArr)
	self.m_fightRecordArr = {}
	self.m_fightRecordArr = fightRecordArr
    self.m_tableView:reloadData()
  -- self.m_scrollView:getContainer():removeAllChildren()
  -- local size = self.ui.m_listNode:getContentSize()
  -- local height = 0 --#self.m_data.bigEvent * 40
  -- local y = height
  -- for i = #fightRecordArr, 1, -1 do
  -- 	local big_data = fightRecordArr[i]
  -- 	y = y + self:createBigLabel(big_data ,y)
	  
  -- end
  -- self.m_scrollView:setContentSize(CCSize(size.width,y ))
  -- self.m_scrollView:setContentOffset(cc.p(0, size.height - y ))
end

function SBFBattleRecordView:createBigLabel(data,sizeHeight)
  self.m_data = data
  local campName = ""
  local toCampName = ""
  local camp = SkyBattlefieldController:getCampById(data.campId)
  if camp then
	  campName = SBFCampCtrl.getInstance():getCampName(camp,camp.angleType)
  end
  local to_camp = SkyBattlefieldController:getCampById(data.toCampID)
  if to_camp then
	  toCampName = SBFCampCtrl.getInstance():getCampName(to_camp,to_camp.angleType)
  end
  local height = 0
  local pos = WorldController:call("getPointByIndex", tonumber(data.pointId))  
  local pos_str = "("..pos.x..","..pos.y..")"
  local time =  os.date("!%H:%M:%S",tonumber(data.createTime)/1000).."  "..getLang(data.dialog,campName,toCampName,pos_str,data.eventParam)
  local anchor = ccp(0, 0.5)
  --time = "52661270=阵营{1}的据点A<c 59eda5ff><h{2}@1><c ffffffff>建筑值低于{3}%"
  --local hyperText = "<s 20><c 16882bff><h " .. getLang("153594") .. "@1>"
  local showText = string.format("<s 18><c 00ff00ff><h%s@1>", getLang("9461795"))
  time = "<s18>"..time
  local pLabel = IFHyperlinkText:call("create", time, cc.size(500,100), false)

  pLabel:setAnchorPoint(anchor)
  

  self.m_scrollView:addChild(pLabel)

  local function onRegisterHyper() self:onClickCondition() end
  local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
  pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)

  pLabel:setPosition(0,sizeHeight+15)

  --label:setDimensions(550, 0)


  -- 分割线
  local iconSpr = CCLoadSprite:createSprite("DEC_fengexian03.png")
  iconSpr:setPosition(0,sizeHeight )
  iconSpr:setRotation(90)
  iconSpr:setScaleY(10)
  self.m_scrollView:addChild(iconSpr)

  -- --1、敌方占领我方的事件，应该是红色字体
  -- --2、我方占领其他阵营建筑，应该是绿色字体
  -- --3、与我方无关的事件，应该是白色字	
  -- if tonumber(data.campId) == self.m_campCtrl.m_cId then
  -- 	label:setColor(cc.c3b(66,192,60))
  -- elseif tonumber(data.toCampID) == self.m_campCtrl.m_cId then
  -- 	label:setColor(cc.c3b(167,39,33))
  -- else
  -- 	label:setColor(cc.c3b(191,191,191))
  -- end
  if pLabel then
	  height = pLabel:getContentSize().height
  end
  return height + 30
end

function SBFBattleRecordView:onClickCondition()
  local pos = WorldController:call("getPointByIndex", tonumber(self.m_data.pointId))   WorldMapView:call("gotoTilePoint", pos)
  WorldMapView:call("gotoTilePoint", pos)
  PopupViewController:call("forceClearAll", true)

end

function SBFBattleRecordView:onClickClose()
  PopupViewController:call("removePopupView", self)
end

function SBFBattleRecordView:onEnter( )
  --self:setTitleName(getLang("684116"))
  gNotifierCenter:listen("update_battle_record", self.updateBattleRecord, self)
end

function SBFBattleRecordView:onExit( )
  gNotifierCenter:ignore("update_battle_record", self.updateBattleRecord, self)
end


function SBFBattleRecordView:onTouchBegan(x, y)
 
  return true
end

function SBFBattleRecordView:onTouchMoved(x, y)
end

function SBFBattleRecordView:onTouchEnded(x, y)
  if (not isTouchInside(self.ui.m_touchNode, x, y)) then
	  PopupViewController:call("removePopupView", self)
  end
end

return SBFBattleRecordView
