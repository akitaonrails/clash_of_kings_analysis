

local OutlandLegendMainView = class("OutlandLegendMainView", function( )
	return PopupBaseView:create()
end)
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_ReportController = require("game.OutlandLegend.report.OLegendReportController").getInstance()
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()
local ccud = cc.UserDefault:getInstance()

local TAG_WIDTH = 4700 
local TAG_HEIGHT = 4096

local MainViewStateType = {
	Common = 1 ,
    OpenInfo = 2,
	OpenMethod = 3,
}
function OutlandLegendMainView:create()

	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_slow_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_bust")
	
    local view = OutlandLegendMainView.new()
    Drequire("game.OutlandLegend.OutlandLegendMainView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function OutlandLegendMainView:ctor()
  
 
end


--miniMap
function OutlandLegendMainView:initView()

	self.ui.m_titleTxt:setString(getLang("52902681"))

	 self.mapListOpen = false  
	 self.mapListView  = nil 

	 self.tmpCurrPointId = OL_Controller.currPointId
     self.map =  Drequire("game.OutlandLegend.map.OutlandLegendPage1"):create(self)
     self.ui.m_pMapNode:addChild(self.map)

    local cmd = OLegendItemController:getInstance():getItemCmd()
	cmd:reqBagData()

    return true
end

--刷新UI的方法
function OutlandLegendMainView:refreshMainView(type,data)
	self.currMainViweState = type
	if  self.currMainViweState == MainViewStateType.Common then 

		self.map:setVisible(true)
		self.ui.m_pNodePointInfoNode:setVisible(false)
		self.ui.m_pNodeBottom:setVisible(true)
		self.map:updateUnLockTouchEvents(true)
		self.ui.m_pNodeBattleView:setVisible(false)

	    self.ui.m_backBtn:setVisible(true)
		self.ui.m_pControlButton11:setVisible(true)
		self.ui.m_pControlCommon:setVisible(false)

	elseif self.currMainViweState == MainViewStateType.OpenInfo then 
		 
		if not self.mPointView  then 
			self.mPointView =  Drequire("game.OutlandLegend.mapUi.OLegendMPointInfoView"):create(data)
			self.mPointView:setCloseCallback(function()
				self:onBackCommon()
			end)
			self.ui.m_pNodePointInfoNode:addChild(self.mPointView)
		else
			self.mPointView:refreshPointInfoView(data)
		end 
		
		self.map:setVisible(true)

		self.ui.m_pNodePointInfoNode:setVisible(true)
		self.ui.m_pNodeBattleView:setVisible(false)

		self.ui.m_pNodeBottom:setVisible(false)
		self.tmpCurrPointId = data.baseData.point_Id --设置选择的类型 

		self.map:updateUnLockTouchEvents(false)
	    
		self.ui.m_backBtn:setVisible(false)
		self.ui.m_pControlButton11:setVisible(false)
		self.ui.m_pControlCommon:setVisible(true)

	elseif self.currMainViweState == MainViewStateType.OpenMethod then 
	    
		self.tmpCurrPointId = data
		if  self.tmpCurrPointId == "" then 
             return 
		end 
		self:closeMPointListView()
		self.map:refreshCurrMapScale(self.tmpCurrPointId)
		self:refreshMainView(MainViewStateType.Common,nil)
       
	   

		
		local parmas = OL_MapController:getMapPointInfo(self.tmpCurrPointId)
	
		local view =  Drequire("game.OutlandLegend.battle.OLegendBattleMainView"):create(parmas)
		PopupViewController:addPopupView(view)

	end 
end 

function OutlandLegendMainView:refreshIntoFight(tbl)
	self.map:selectMapPoint(tbl.unSelectPoint,OL_Controller.currPointId)
end 

function OutlandLegendMainView:initTouchHandle()

	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

end 


function OutlandLegendMainView:unMoveScene()
    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()
    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", true)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", true)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
    end
end 


function OutlandLegendMainView:initMapPoint(tbl)
	self.map:setMapPoint()

	if tbl.currPoint ~= ""  then 
		self:gotoPoint(tbl.currPoint)
	else  
		local defaultPoint = OL_Controller:getOutlandLegendModle():getSetings_default().initPoint

		if defaultPoint and  defaultPoint ~= "" then
			OL_Controller.currPointId = defaultPoint
			self:gotoPoint(defaultPoint)
		else  
			self:refreshMainView(MainViewStateType.Common,nil)
		end 
		
	end 
end 

function OutlandLegendMainView:gotoPoint(tbl)
	
	self:refreshMainView(MainViewStateType.OpenMethod,tbl)
end 

function OutlandLegendMainView:unlock_update()
  
	if #OL_Controller.unlcokList> 0 then 
		local data = OL_Controller.unlcokList[1]	
		if data.id == "1020" then 
			self.map:moveToMapPointAndUnlock_S(data.id,OL_Controller.unlcokList)
		else
			self.map:moveToMapPointAndUnlock(data.id)
		end
		OL_Controller.unlcokList = {}
	end 
	
end 
function OutlandLegendMainView:onEnter()

    self:unMoveScene()

	gNotifierCenter:listen("close_map_point_listView", self.closeMPointListView, self)
	gNotifierCenter:listen("outlandLegend_select_map_point", self.selectMapPoint, self)
	gNotifierCenter:listen("outlandLegend_gotoPoint", self.gotoPoint, self)
	gNotifierCenter:listen("outlandLegend_initMapPoint", self.initMapPoint, self) 
	gNotifierCenter:listen("push.outland.map.update", self.updateMapPoint, self) 
	gNotifierCenter:listen("outlandLegend_refreshFight", self.refreshIntoFight, self)
	gNotifierCenter:listen("outlandLegend_check_unlock", self.unlock_update, self)

    OL_Controller:requestStageList()
	OL_Controller:requesEffectList()
	OL_Controller:requesMonsterList()
	OL_ReportController:reqGetTjCollectInfo()
	OL_ChapterController:reqChapterRewardStatus()
end 
function OutlandLegendMainView:updateMapPoint(tbl)
	self.map:updateMapPoint(tbl)
end 
function OutlandLegendMainView:onExit()
	self:moveScene()
	gNotifierCenter:ignore("close_map_point_listView", self.closeMPointListView, self)
	gNotifierCenter:ignore("outlandLegend_select_map_point", self.selectMapPoint, self)
	gNotifierCenter:ignore("outlandLegend_initMapPoint", self.initMapPoint, self)
	gNotifierCenter:ignore("outlandLegend_gotoPoint", self.gotoPoint, self)
	gNotifierCenter:ignore("push.outland.map.update", self.updateMapPoint, self) 
	gNotifierCenter:ignore("outlandLegend_refreshFight", self.refreshIntoFight, self)
	gNotifierCenter:ignore("outlandLegend_check_unlock", self.unlock_update, self)
  end 

--选中后收起列表 
function OutlandLegendMainView:selectMapPoint(point_Id)
   self:closeMPointListView()
   
    local tbl = OL_MapController:getMapPointInfo(point_Id)

	if tbl.status == OL_MapController.MPointState.UNACAILBLE  then 
		return 
	end 

    local function selfCallback() 
		Dprint("打开详情")
	
		local tbl = OL_MapController:getMapPointInfo(point_Id)
		self:refreshMainView(MainViewStateType.OpenInfo,tbl) 
    end
   --检测是否再详情UI 如果在 先关闭 然后在移动
   if self.currMainViweState == MainViewStateType.OpenInfo then 
	     

		self.map:refreshCurrMapScale(self.tmpCurrPointId)
		self:refreshMainView(MainViewStateType.Common)

		local function deleyRunAction()
			self.map:moveToMapPoint(point_Id,selfCallback,true)
		end 

		self:runAction(utils.getDelayAction(0.5, deleyRunAction))
   else
		self.map:moveToMapPoint(point_Id,selfCallback,true)
   end 
 
  
   --移动地图 并打开详情页 
   
end


function OutlandLegendMainView:moveScene()
    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()

    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", false)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", false)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end
end

 
function OutlandLegendMainView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)

    return false 
end

function OutlandLegendMainView:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

function OutlandLegendMainView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    
    
end 

function OutlandLegendMainView:onBackCommon()
	if self.currMainViweState == MainViewStateType.OpenInfo then 
		
		self.map:refreshCurrMapScale(self.tmpCurrPointId)
	
		
		self:refreshMainView(MainViewStateType.Common)
	end 
end 
-- function OutlandLegendMainView:doClickBackBtn()
--     -- self:call("closeSelf")
--     PopupViewController:call("removeLastPopupView")
-- end
function OutlandLegendMainView:closeMPointListView()

	if self.mapListView then 
		--self.mapListView:cleanData()
		self.mapListView:setVisible(false)
		self.mapListOpen = false 
	end 

end 

function OutlandLegendMainView:onMPointListView()
   
	if self.mapListOpen then 
		self.mapListView:setVisible(false)
		self.mapListOpen = false 
	else 
		if not self.mapListView then 
			self.mapListView =  Drequire('game.OutlandLegend.mapUi.OLegendMPointListView').create(OL_Controller.m_OLAreaId)
			self.mapListView:setPosition(ccp(-160,-548))
			self.ui.m_pNodeMapList:addChild(self.mapListView)
		end 
		self.mapListOpen = true 
		self.mapListView:updateView()
		self.mapListView:setVisible(true)
	end 
end


function OutlandLegendMainView:onCloseClick()
	
	local function confirmFunc()
		self:call("closeSelf")
	end
	local dialog = YesNoDialog:show(getLang("52903085"), confirmFunc)
	dialog:call("showCancelButton")
end

function OutlandLegendMainView:onButtonFight()
   
   if OL_Controller.currPointId ~= "" then 
    
	self:gotoPoint(OL_Controller.currPointId)

   end 
end


return OutlandLegendMainView