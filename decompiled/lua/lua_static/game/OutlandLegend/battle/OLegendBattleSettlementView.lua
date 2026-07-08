

local OLegendBattleSettlementView = class("OLegendBattleSettlementView",PopupBaseView)
local OLegendBattleSettlementCell = class("OLegendBattleSettlementCell", cc.Layer)

local RecommendItemCell = class("RecommendItemCell",cc.Layer)

local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

function OLegendBattleSettlementView:create(params)
    
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_03")

	OL_Controller:loadEnemyRes()
	
    local view = OLegendBattleSettlementView.new()
    Drequire("game.OutlandLegend.battle.OLegendBattleSettlementView_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function OLegendBattleSettlementView:ctor()

end

function OLegendBattleSettlementView:initView(params)
   
	    self:call("setModelLayerOpacity", 0)
		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
			print("touchHandle", eventType, x, y)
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
		self.m_selectItemId = ""
		self.curPageIdx = 1
		self.prePageIdx = self.curPageIdx
		self.m_pageArr = params
		self.dominionMaxPage = #self.m_pageArr
	    self:initPageNode()
		self:refreshScrollView()

		self.ui.scrollViewMask = cc.LayerColor:create(cc.c4b(0, 0, 0, 0), 500, 100)
		self.ui.scrollViewMask:setPosition(ccp(90, 100))
		self.ui.m_listNode:addChild(self.ui.scrollViewMask)
    return true
end

function OLegendBattleSettlementView:refreshScrollView(  )
	self:refreshPage(self.curPageIdx)
end


function OLegendBattleSettlementView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	self.startTime = os.time()
	if self.m_pageData.battleResult == "0" then
		-- failed
		return isTouchInside(self.ui.m_listNode, x, y)
	else
		-- win
		return isTouchInside(self.ui.m_listNode, x, y) and not isTouchInside(self.ui.scrollViewMask, x, y)
	end
	
end

function OLegendBattleSettlementView:onButtonLogs()

	self:call("closeSelf")
	OL_BattleController:requestEnergy()
	local view = Drequire("game.OutlandLegend.report.OLegendReportView"):create({tab=1})
    PopupViewController:addPopupView(view)
end

function OLegendBattleSettlementView:onButtonOK()
    
	
    self:call("closeSelf")
	
	gNotifierCenter:trigger("outlandLegend_updateRedPt")

	OL_BattleController:requestEnergy()
	
	if OL_BattleController.forceGotoPointId ~= "" then 
		OL_BattleController.forceGotoPointId = ""
		local function confirmFunc()
			local view = Drequire("game.OutlandLegend.report.OLegendReportView"):create({tab=1})
    		PopupViewController:addPopupView(view)
		end
		local dialog = YesNoDialog:show(getLang("52903583"), confirmFunc)
		dialog:call("showCancelButton")
	end 
	gNotifierCenter:trigger("outlandLegend_close_updateInfo")
	
end 
function OLegendBattleSettlementView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_listNode, x, y) == false then
		return 
	end
	local angle = math.atan2(y - self.startTouchPt.y, x - self.startTouchPt.x) / math.pi * 180
	if angle > -150 and angle < -30 then
		return
	end
	if angle > 30 and angle < 150 then
		return
	end
	if os.time() - self.startTime > 1 then
		return
	end
	local winsize = getWinSize()
	if math.abs(x - self.startTouchPt.x) < winsize.width * 0.2 then
		return
	end
	if x - self.startTouchPt.x > 0 then
		self:changePage(false)
	else
		self:changePage(true)
	end
end

function OLegendBattleSettlementView:changePage( be_plus )
	
	if be_plus == true then
		if self.curPageIdx >= #self.m_pageArr then 
			return
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx + 1
	else
		if self.curPageIdx <= 1 then
		 	return 
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx - 1
	end

	self:refreshView()
end

function OLegendBattleSettlementView:onExit()
	
end 

function OLegendBattleSettlementView:onEnter()

end 

function OLegendBattleSettlementView:refreshView()
	
	self:refreshPageView()
	
end

function OLegendBattleSettlementView:refreshPageView(  )
	if self.prePageIdx ~= self.curPageIdx then
		local dis = -640
		if self.curPageIdx < self.prePageIdx then
			dis = 640
		end
		local posy = self.ui.m_listNode:getPositionY()
		local move1 = cc.MoveTo:create(0.1, cc.p(dis, posy))

		local fun1 = function (  )
			self.ui.m_listNode:setPositionX(-dis)
			self:refreshScrollView()
		end
		local callFun1 = cc.CallFunc:create(fun1)
		local move2 = cc.MoveTo:create(0.1, cc.p(0, posy))

		local fun2 = function (  )
			self.ui.m_listNode:setPositionX(0)
			self.prePageIdx = self.curPageIdx
			self:refreshPageNode()
		end
		local callFun2 = cc.CallFunc:create(fun2)

		self.ui.m_listNode:stopAllActions()
		self.ui.m_listNode:runAction(cc.Sequence:create(move1, callFun1, move2, callFun2))
	else
		self.ui.m_listNode:stopAllActions()
		self.ui.m_listNode:setPositionX(0)
		self:refreshScrollView()
	end
end


function OLegendBattleSettlementView:refreshPage(page)
	local data = self.m_pageArr[page]
	self.m_pageData = data
	if not self.ballNode then
		local skillBall = OLegendBattleSettlementCell:create()
		self.ui.m_listNode:addChild(skillBall)
		--skillBall:setPosition(self.ui.m_listNode:getContentSize().width/2,0)
		self.ballNode = skillBall
	end
	self.ballNode:setData(data)
end


function OLegendBattleSettlementView:initPageNode()
	self.ui.m_pageNode:removeAllChildren()
    if self.dominionMaxPage <= 1 then return end
	self.pointArr = {}
	local basePosX = 25
	local firstPosX = - (self.dominionMaxPage - 1)/2 * basePosX
	for i=1, self.dominionMaxPage do 
		local pointSpr1 = CCLoadSprite:createSprite("ui_oLegend_icon_02.png") 
		local pointSpr2 = CCLoadSprite:createSprite("ui_oLegend_icon_01.png") --ICF_shenqi_shengjidianliang
        local pos1OffsetX = 0
        local pos1OffsetY = -10

		pointSpr1:setScale(0.5)
		pointSpr2:setScale(0.5)

        pointSpr1:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		pointSpr2:setPosition(cc.p(firstPosX + (i-1)*basePosX + pos1OffsetX, 0))
		self.ui.m_pageNode:addChild(pointSpr1)
		self.ui.m_pageNode:addChild(pointSpr2)
		local data = {p1 = pointSpr1, p2 = pointSpr2}
		table.insert(self.pointArr, #self.pointArr+1, data)
	end
	self:refreshPageNode()
end

function OLegendBattleSettlementView:refreshPageNode()
	for i=1, #self.pointArr do
        self.pointArr[i].p2:setVisible(self.curPageIdx == i)
	end
end


---------------------------OLegendBattleSettlementCell----------------------------------

function OLegendBattleSettlementCell:create()
    local view = OLegendBattleSettlementCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendBattleSettlementCell.ccbi",0,nil,true,nil)

	if view:initView() == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function OLegendBattleSettlementCell:initView()

	self:initSpine()
    return true
end

function OLegendBattleSettlementCell:initSpine()
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "sk_oLegendBattle_win.json"
	local atlas = dpath .. "sk_oLegendBattle_win.atlas"
	self.ui.m_pSpriteCard:setPositionY(self.ui.m_pSpriteCard:getPositionY() + 5) -- set
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.m_expSpine = IFSkeletonAnimation:call("create", json, atlas)

		if self.m_expSpine then 
			self.m_expSpine:setAnimation(0, "animation", true)
			self.ui.m_pNodeSpine:addChild(self.m_expSpine)
		end 
		
	end
end 

function OLegendBattleSettlementCell:setData(data)

	local str = data.battleResult == "1" and  getLang("105117") or getLang("105118")

	--self.ui.m_pNodeAndroid1:setVisible(isAndroid())
--	self.ui.m_pNodeAndroid:setVisible(isAndroid())

	self.ui.m_pNodeItemView:setVisible(data.battleResult == "1")
	self.ui.m_pNodeSpine:setVisible(data.battleResult == "1")
	self.ui.m_pSpriteBgWin:setVisible(data.battleResult == "1")
	self.ui.m_pSpriteBgLose:setVisible(not (data.battleResult == "1"))

	--self.ui.m_pLabelDes:setVisible(not (data.battleResult == "1"))
	self.ui.m_pScale9Sprite29:setVisible(not (data.battleResult == "1"))

	local monsterData = OL_Controller:getMonsterDataById(data.monsterId)
	local winNum = monsterData and atoi(monsterData.victoryCount) or 0

	if data.battleResult == "1" and data.isFirstWin == "1" then 
		self.ui.m_pLabelResult:setString(getLang("52903575"))
	else 
		self.ui.m_pLabelResult:setString(str)


	end

	-- 战斗失败
	local monsterCfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(data.monsterId)
	local weaponTypeData = OL_Controller:getOutlandLegendModle():getOutlandLegendTypeConfig()
	local icon = CCLoadSprite:call("getSF", weaponTypeData[monsterCfg.monster_power_type].mini_icon..".png")
	self.ui.m_pSpriteAtt:setSpriteFrame(icon)
     
	local img = monsterCfg.image  

	if data.battleResult == "0" and winNum == 0 then 
		img = "card_oLegend_enemy_default"
	end 
	local sf = CCLoadSprite:call("getSF", img..".png")

	if sf then 
		self.ui.m_pSpriteCard:setSpriteFrame(sf)
		self.ui.m_pSpriteCard:setPositionY(self.ui.m_pSpriteCard:getPositionY()) -- set
	end 
	
   
	local str = getLang(monsterCfg.name)
	local str1 = getLang("3200051")
	local str2 = getLang(monsterCfg.desc)
	self.ui.m_pLabelName:setString(getLang(monsterCfg.name))
	self.ui.m_pLabelReward:setString(getLang("3200051"))
	--self.ui.m_pLabelDes:setString(getLang(monsterCfg.desc))

	local width = self.ui.m_pLabelName:getContentSize().width
	local offestX =  -   (width + 40)/2
    
	local len = (width + 50)
	self.ui.m_pScale9Sprite29:setContentSize(cc.size(len,50))
	self.ui.m_pScale9Sprite29:setPositionX(-20)

	local offestY =  (data.battleResult == "1") and  196 or 45

	self.ui.m_pNodeName:setPosition(ccp(offestX,offestY))

	self.itemArray = data.reward  or  {}
    
	self:initWarTableView()
    
	self.ui.m_pSpritehuxi:stopAllActions()
    
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pSpritehuxi, ( not (data.battleResult == "1")))
	
	self:bgAction(self.ui.m_pSpritehuxi)
end
function OLegendBattleSettlementCell:initWarTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeReward:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeReward:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 


function OLegendBattleSettlementCell:cellSizeForTable(tab, idx)

	return 72,72
end 

function OLegendBattleSettlementCell:tableCellAtIndex(tab, idx)

	if idx >= #self.itemArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.itemArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = RecommendItemCell:create() --默认为0
	end

	cell:refreshCell(itemData)

	return cell

end 

function OLegendBattleSettlementCell:numberOfCellsInTableView()
    return #self.itemArray
end 

function OLegendBattleSettlementCell:bgAction(bg)
	local fadeIn   = cc.FadeIn:create(1)
		local delay    = cc.DelayTime:create(0.5)
		local fadeOut  = cc.FadeOut:create(1)
		local sequence = cc.Sequence:create(fadeIn, delay, fadeOut)
		local action   = cc.RepeatForever:create(sequence)
		bg:runAction(action)
end 

---------------------RecommendItemCell-----------------------

function RecommendItemCell:create()
	  
    local view = RecommendItemCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendItemCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function RecommendItemCell:init()

	return true 
end 


function RecommendItemCell:refreshCell(params)
   
	 self.ui.m_pNodeNum:setVisible(true)
     self.config = params
	
	 --m_numLabel
	 self.ui.m_picNode:removeAllChildren()
    --  local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.config.value.itemId)

     local tbl  = {itemId = self.config.value.itemId,type = tonumber(self.config.type) , num = self.config.value.num or 0}


    
	 
     LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_picNode,94, nil,self.ui.m_numLabel, nil, true)
	 
     self:setScale(0.6)
end 

return OLegendBattleSettlementView