--点信息
local OLegendMPointInfoView = class("OLegendMPointInfoView",cc.Layer)

local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OLegendUnlockConditionCell = class("OLegendUnlockConditionCell",cc.Layer)
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()
local OL_ItemController = require("game.OutlandLegend.bag.OLegendItemController").getInstance()
local ButtonSmoker = Drequire("Editor.ButtonSmoker")

function OLegendMPointInfoView:create(config)
    local view = OLegendMPointInfoView.new()
     Drequire("game.OutlandLegend.mapUi.OLegendMPointInfoView_ui"):create(view, 0)
	if view:initView(config) == false then
		return nil
	end
  	return view
end

function OLegendMPointInfoView:ctor()
  
end

function OLegendMPointInfoView:setCloseCallback(callback)
	self.closeCallback = callback
end

function OLegendMPointInfoView:initWarTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeLockList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeLockList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 


function OLegendMPointInfoView:cellSizeForTable(tab, idx)

	return 560,36
end 

function OLegendMPointInfoView:tableCellAtIndex(tab, idx)

	if idx >= #self.itemArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.itemArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = OLegendUnlockConditionCell:create() --默认为0
	end

	cell:refreshCell(itemData)

	return cell

end 

function OLegendMPointInfoView:numberOfCellsInTableView()
    return #self.itemArray
end 

function OLegendMPointInfoView:updateView(config)
     
	self:closeSchedule()

	self.cdTime = 0
	local sf = CCLoadSprite:call("getSF",config.baseData.area_icon..".png")
	self.ui.m_pSpriteIcon:setSpriteFrame(sf)
	self.ui.m_pLabelName:setString(getLang(config.baseData.area_name) )

	self.ui.m_pLabelLevel:setVisible(false)
	self.ui.m_pLabelDes:setString(getLang(config.baseData.area_desc))
	--self.ui.m_pLabelTime:setVisible(config.status == OL_MapController.MPointState.LOCKED_CANNOT_PLAY)
	self.ui.m_pNodeTime:setVisible(config.status == OL_MapController.MPointState.LOCKED_CANNOT_PLAY)

	self.ui.m_pControlButton36:setEnabled(config.status == OL_MapController.MPointState.UNLOCKED)
	self.ui.m_pNodeShop:removeAllChildren()
	if config.status == OL_MapController.MPointState.UNLOCKED or config.status == OL_MapController.MPointState.UNLOCKED_CAN_PLAY then 
		self:setPointShopIcons()
	
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pbg2, false)
		self.ui.m_pNodeShop:setVisible(true)
		self.ui.m_pNodeLockList:setVisible(false)
		self.ui.m_pLabelTTF35:setString(getLang("52902929"))
	elseif config.status == OL_MapController.MPointState.LOCKED then 
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pbg2, true)
		self.ui.m_pLabelTTF35:setString(getLang("194016"))
		self.ui.m_pNodeShop:setVisible(false)
		self.ui.m_pNodeLockList:setVisible(true)
		
		
	    self.itemArray =   self:getListData(config.baseData)
		if #self.itemArray > 0 then 
			self:initWarTableView()
		end 
	elseif config.status == OL_MapController.MPointState.LOCKED_CANNOT_PLAY then
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pbg2, true)
		self.ui.m_pLabelTTF35:setString(getLang("194016"))
		self.ui.m_pNodeShop:setVisible(false)
		self.ui.m_pNodeLockList:setVisible(false)
      
		self:updateLockTime()
	end 

end 
function OLegendMPointInfoView:refreshPointInfoView(config)
    self:closeSchedule()
	self.ui.m_pControlButton36:setEnabled(false)
	self.config = config
	
	OL_Controller:requestCheckPoint(self.config.baseData.point_Id)
end


function OLegendMPointInfoView:updateTime(dt)
    local nowTime =  getTimeStamp() 
	
    local ds = (self.cdTime/1000  - nowTime ) 
    if ds > 0 then 
     --	self.ui.m_pLabelTime:setString(getLang("52903596",format_time(ds)))
		self:createRichContent(ds)
    else 
        self:closeSchedule()
      --  self.ui.m_pLabelTime:setVisible(false)
	     self.ui.m_pNodeTime:setVisible(false)
		OL_Controller:requestCheckPoint(self.config.baseData.point_Id)
    end 
 end 
 function OLegendMPointInfoView:createRichContent( ds )
	-- 富文本
	self.ui.m_pNodeTime:removeAllChildren()
	local richText = IFHyperlinkText:call("create", getLang("52903596",format_time(ds)), cc.size(400,0), true)
	richText:setAnchorPoint(ccp(0.5, 0.5))
	self.ui.m_pNodeTime:addChild(richText)
	--richText:setPosition(self.ui.m_lbl:getPosition())
end

function OLegendMPointInfoView:createMoonOrDreamRich(str)
	-- 富文本
	self.ui.m_pNodeTime:removeAllChildren()
	local richText = IFHyperlinkText:call("create", getLang(str), cc.size(400,0), true)
	richText:setAnchorPoint(ccp(0.5, 0.5))
	self.ui.m_pNodeTime:addChild(richText)
	--richText:setPosition(self.ui.m_lbl:getPosition())
end

function OLegendMPointInfoView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function OLegendMPointInfoView:updateLockTime()
	local nowTime =  getTimeStamp() 
	local pointNetData  =  OL_MapController:getMapModule():getMPointData(self.config.baseData.point_Id)
	self.cdTime = tonumber(pointNetData.cdTime) 
	if pointNetData.id == "1013" or pointNetData.id == "1014" then 
		if pointNetData.id == "1013" then
			self:createMoonOrDreamRich("52903993")
		elseif pointNetData.id == "1014" then
			self:createMoonOrDreamRich("52903992")
		end
		return false 
	end
	local ds =  tonumber(self.cdTime) /1000  - nowTime 
 
	if ds > 0 then 
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self:updateTime()
    end 

	
end 
function OLegendMPointInfoView:onCloseSelf()
	Dprint("closeSelf")
	self:closeSchedule()
	if self.closeCallback then
		self.closeCallback()
	end
end

function OLegendMPointInfoView:setPointShopIcons()
    
	local str = self.config.baseData.exchange
	self.ui.m_pNodeShop:removeAllChildren()

	if str == nil or str == "" then
		local tip = cc.LabelTTF:create(getLang("52903478"), "Helvetica", 20)
		tip:setColor(cc.c3b(163,163,163))
		self.ui.m_pNodeShop:addChild(tip)
		return
	end 
	local shopArr = string.split(str,";")
	local widthAll = 0
	self.ui.m_pNodeShop:setPositionX(0)
	--self.ui.m_pNodeShop:removeAllChildren()

	-- type1 = 52902925=商店, 2 = 52902926=铁匠铺, 3 = 52902927=中间人
	local typeToName = {"52902925", "52902926", "52902927"}
	for index = 1,#shopArr do
		local data = OL_ItemController:getItemModle():getExchangeGroupById(shopArr[index])
		local iconNode = CCNode:create()

		local bg = CCLoadSprite:createSprite("Common666_wupin_BG.png")
		bg:setAnchorPoint(ccp(0.5,0.5))
		iconNode:addChild(bg)
         
		local bg1 = CCLoadSprite:createSprite("Common666_wupin_BG_bai.png")
		bg1:setAnchorPoint(ccp(0.5,0.5))
		iconNode:addChild(bg1)
        

		-- local namebg = CCLoadSprite:createSprite("Common666_xinxiBG_01.png");
		-- namebg:setPositionY(-50)
		-- namebg:setScaleX(0.8)
		-- iconNode:addChild(namebg)


		local iconStr = OLegendItemController:getInstance():getItemModle():getExchangeIconById(shopArr[index])
		local icon = CCLoadSprite:createSprite(iconStr..".png")
		iconNode:addChild(icon)
		local name = cc.Marquee:createEasy(getLang(typeToName[tonumber(data.type)]), {x=0, y=0, width=icon:getContentSize().width, height=25}, 16, 8)
		name:setAnchorPoint(ccp(0.5,0))
		name:setPositionY(-75)
		iconNode:addChild(name)
		
		local width = icon:getContentSize().width

		local pos  = (index -1 )*(width + 20)
		iconNode:setPositionX(pos)
		self.ui.m_pNodeShop:addChild(iconNode)
		widthAll = pos
	end

	self.ui.m_pNodeShop:setPositionX(-widthAll/2)
	
 end 
 
 function OLegendMPointInfoView:onButtonGo()
	

	if self.config.baseData.point_Id ==  self.cleanPoint then 
		gNotifierCenter:trigger("outlandLegend_gotoPoint",self.config.baseData.point_Id)
		return 
	end 
	if self.isCanGo then 
		gNotifierCenter:trigger("outlandLegend_gotoPoint",self.config.baseData.point_Id)
	else 
        local mapConfig = OL_MapController:getMapModule():getMapPointConfigById(self.cleanPoint)
       
		if mapConfig  then 
			local function confirmFunc()
				gNotifierCenter:trigger("outlandLegend_gotoPoint",self.config.baseData.point_Id)
			end
			local dialog = YesNoDialog:show( getLang("52903177",getLang(mapConfig.area_name)), confirmFunc)
			dialog:call("showCancelButton")
		else 
			gNotifierCenter:trigger("outlandLegend_gotoPoint",self.config.baseData.point_Id)
	
		end 
		

	end 

	
end 

 --现在这里做测试 后续放到其他位置 
function OLegendMPointInfoView:getTouchIcon(data,beTouch,callBack)
	local iconNode = CCNode:create()

    local bg = CCLoadSprite:createSprite("Common666_lingzhuzhuangbei_jin.png")
	bg:setAnchorPoint(ccp(0.5,0.5))
    iconNode:addChild(bg)

   
  --  local pngName = isOpen and config.area_icon or "ui_oLegend_witansuo"
    local pngName = "item_51badge"
    local icon = CCLoadSprite:createSprite(pngName..".png")
    iconNode:addChild(icon)
    
	local iconSize = bg:getContentSize().width
	if beTouch then
		local touchLayer = cc.Layer:create()
		iconNode:addChild(touchLayer)
		touchLayer:setName('touchLayer')
		touchLayer:setContentSize(cc.size(iconSize, iconSize))
		touchLayer:setPosition(cc.p(0-iconSize*0.5, 0-iconSize*0.5))
		touchIcon = bg or touchLayer


		local descNode = nil
		local touchBeginFlag = false
		local touchHandle = nil
		local touchPoint = nil

  		touchHandle = function( eventType, x, y, user_data, fromAction )
			if eventType == "began" then
				if iconNode:isVisible(true)
					and (not touchParentNode or touchInside(touchParentNode, x, y))
					and touchInside(touchIcon, x, y) then

					local touchTime = otherParams and otherParams.touchShowTime
					if touchTime and not fromAction then
						local actTag = 101
						if iconNode:getActionByTag(actTag) then
							iconNode:stopActionByTag(actTag)
						end

						local act = cc.Sequence:create(cc.DelayTime:create(touchTime),cc.CallFunc:create(function (  )
							touchHandle(eventType, x, y, nil, true)
						end))
						act:setTag(actTag)
						iconNode:runAction(act)
						return true
					end
					if iconNode.__touch_ev then
						touchPoint = ccp(x, y)
					end
					touchLayer.x = x
					touchLayer.y = y
					local curView = PopupViewController:call("getCurrentPopupView")
					if curView then
						local newPos = curView:convertToNodeSpace(cc.p(x, y))
						local name = data.name or "name"
		
        				local content  = data.content or "content"
        				local setColor
						if descNode then
							descNode:removeFromParent()
		            		descNode=nil 
						end
					    descNode = CommonItemDescNode:call("create", name, content, false)
						curView:addChild(descNode)
						descNode:setName('pop_descNode')
					    local size = descNode:getContentSize()
					    local winSize = curView:getContentSize()
					    if newPos.x < size.width *0.5+10 then
					    	newPos.x = size.width *0.5+10
				    	elseif newPos.x > winSize.width - size.width *0.5-10 then
				    		newPos.x = winSize.width - size.width *0.5-10
					    end
					    if setColor then
					    	descNode:call("setContentColor", setColor)
					    end
					    newPos.y = newPos.y + size.height * 0.5
					    if newPos.y > winSize.height - size.height *0.5-90 then
					    	newPos.y = winSize.height - size.height *0.5-90
					    end
					    descNode:setPosition(newPos)
					    -- touchLayer.descNode = descNode
					    if touchLayer.extraTxt then
					    	descNode:call('setExtraText', touchLayer.extraTxt)
					    end
						return true
					end
				end
			elseif eventType == "moved" then
				if descNode and cc.pGetDistance(cc.p(touchLayer.x, touchLayer.y), cc.p(x,y)) > 20 then
					descNode:removeFromParent()
		            descNode=nil 
		        end
			else
				if iconNode:getActionByTag(101) then
					iconNode:stopActionByTag(101)
				end
				if descNode then
					descNode:removeFromParent()
		            descNode=nil 
				end
				if iconNode.__touch_ev and touchPoint and ccpDistance(touchPoint, ccp(x, y)) < 10 then
					touchPoint = nil
					iconNode.__touch_ev:emit(iconNode)
				end
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)
	end


	return iconNode 
end 

--miniMap
function OLegendMPointInfoView:initView(config)
    self.config = config
	self:refreshPointInfoView(config)
	self.isCanGo = true
	self.cleanPoint = ""
	
	
	local  isScale ,scale = self:getIsLowView()
	if isScale then
		self.ui.m_pNodeInfo:setScale(scale)
	end 

	self.ui.m_pNodeAndroid:setVisible(isAndroid())
    self.ui.m_pControlButton36:setEnabled(false)
    return true
end

function OLegendMPointInfoView:getIsLowView()
	local rootScale =  640/1336
     
	local _realSize = cc.Director:getInstance():getOpenGLView():getFrameSize()
	local _realScale = _realSize.width/_realSize.height
	
	if _realScale <= rootScale then 
	   return false,1
	end 

	local scale  =  (rootScale/_realScale) 
	return true,scale
end 

function OLegendMPointInfoView:updateChick(tbl)
	self.isCanGo = not (tbl.need == "1")
	self.cleanPoint = tbl.pointId
     

	if self.config.status ~= tonumber(tbl.status)  then 

		local arr = {}
		table.insert(arr,{id = self.config.baseData.point_Id,status = tonumber(tbl.status),cdtime = tonumber(tbl.cdtime)  or 0})

		OL_MapController:getMapModule():setMapData(arr)
		local tbl = OL_MapController:getMapPointInfo(self.config.baseData.point_Id)
		self.config = tbl
		self:updateView(tbl)
		gNotifierCenter:trigger("push.outland.map.update",arr)
    else 
		self:updateView(self.config)
	end 


end 

function OLegendMPointInfoView:onEnter()
    
	gNotifierCenter:listen("outland.double.check", self.updateChick, self)
end 

function OLegendMPointInfoView:onExit()
	gNotifierCenter:ignore("outland.double.check", self.updateChick, self)
	self:closeSchedule()
end 

function OLegendMPointInfoView:getListData(params)
	local data = {}
	local unlock_conditions = OL_MapController:getMapModule():getMPointUnlockCondition(params.point_Id)
	local cfg = OL_MapController:getMapModule():getMapUnlockConfig()
	for key, v in pairs(unlock_conditions) do
		if cfg[v.id] then
			local count = OLegendItemController:getInstance():getItemModle():getItemCountById(cfg[v.id].key)
			table.insert(data, {cfg=cfg[v.id],cur=count,complete = v.complete})
		end
	end
	
	return data
end
---------------------OLegendUnlockConditionCell-----------------------

function OLegendUnlockConditionCell:create()
	  
    local view = OLegendUnlockConditionCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendUnlockConditionCell.ccbi",0,nil,true, {"onButtonGo"})
	if view:init() then
		return  view
	end 
	
	return nil 
end  


function OLegendUnlockConditionCell:onButtonGo()

	gNotifierCenter:trigger("outlandLegend_select_map_point",self.mPointId)
	
end 

function OLegendUnlockConditionCell:init()
  
	return true 
end 


function OLegendUnlockConditionCell:refreshCell(params)
   
	 ButtonSmoker:setText(self.ui.m_pControlGo, "164952")
     self.itemId = params.cfg.key
	 self.mPointId =  params.cfg.unlock_method
	 --m_numLabel

	 self.type =  params.cfg.type
	 self.ui.m_pNodeImge:removeAllChildren()
     
	-- self.ui.m_pNodeItem:setVisible(self.type == "1")
	 if self.type == "1" then 

		self.ui.m_pLabelUseNum:setVisible(true)
		self.ui.m_pLabelCurNum:setVisible(true)

		local tbl = {itemId = self.itemId,type = 9, num = 0}
		local useNum = tonumber(params.cfg.num)
		self.ui.m_pLabelUseNum:setString("/"..useNum)
		self.ui.m_pLabelCurNum:setString(params.cur)
	   
		if params.cur < useNum then 
		   self.ui.m_pLabelCurNum:setColor(cc.c3b(255,0,0))
		else 
		   self.ui.m_pLabelCurNum:setColor(cc.c3b(255,255,255))
		end 
		self.ui.m_pMarquee6:setString(getLang(params.cfg.unlock_desc))
		LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_pNodeImge,32, nil,nil, nil, true)
		
		self.ui.m_pMarquee6:setColor(cc.c3b(238,220,159))

		self.ui.m_pNode10:setVisible(false)
	 else 
		self.ui.m_pLabelUseNum:setVisible(false)
		self.ui.m_pLabelCurNum:setVisible(false)
		self.ui.m_pMarquee6:setString(getLang(params.cfg.unlock_desc))
		self.ui.m_pMarquee6:setColor(cc.c3b(238,220,159))
		self.ui.m_pNode10:setVisible(true)
        
		self.ui.m_pSpriteOver:setVisible(params.complete == "1")
		self.ui.m_pSpriteUnOver:setVisible(not (params.complete == "1") )
       
		local taskData = OL_ChapterController:getChapterSubtaskCfgById(params.cfg.key) 

		local spr = CCLoadSprite:createSprite(string.format("%s.png", taskData.icon))
		--local spr = CCLoadSprite:createSprite("icon_oLegend_mPoint_1007.png")
	
		if spr then 
			
			local size = spr:getContentSize()
			CCCommonUtilsForLua:call('setSpriteMaxSize', spr, 32, true)
			self.ui.m_pNodeImge:addChild(spr)
		end 
		Dprint("")

     
		
	 end  
    -- local item = OLegendItemController:getInstance():getItemModle():getItemConfig(self.itemId)
    
	 
end 


return OLegendMPointInfoView