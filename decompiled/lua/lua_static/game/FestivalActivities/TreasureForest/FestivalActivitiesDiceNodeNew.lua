
---珍宝森林 珍宝列表
local FestivalActivitiesDiceNodeNew = class("FestivalActivitiesDiceNodeNew", cc.Node)

local default_ccb_ui = "game.FestivalActivities.TreasureForest.FestivalActivitiesDiceNodeNew_ui"

function FestivalActivitiesDiceNodeNew:ctor(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName", "treasureForest_face")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesDiceNodeNew:create(actId, ccb_ui)
	local node = FestivalActivitiesDiceNodeNew.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesDiceNodeNew:initNode()
	
	return true
end

function FestivalActivitiesDiceNodeNew:initBase()
	self.controller = require("game.FestivalActivities.TreasureForest.FestivalActivitiesDiceControllerNew").getInstance()
	
	self.help = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
	self.controller:reqData(self.actId)
end

function FestivalActivitiesDiceNodeNew:onEnter()
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:refreshUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
	registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
	registerScriptObserver(self,self.getRewardBack,"MSG_GET_MULTY_REWARD_DETAIL_BACK")	
	registerScriptObserver(self, self.onFestivalActMainCellTouched, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
   
end

function FestivalActivitiesDiceNodeNew:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	unregisterScriptObserver(self,"MSG_GET_MULTY_REWARD_DETAIL_BACK") 
	unregisterScriptObserver(self, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
end
function FestivalActivitiesDiceNodeNew:onFestivalActMainCellTouched(ref)
	if ref then
		local data = dictToLuaTable(ref)
		if data and data.activityId == self.actId then
            self:refreshRed()
		end
	end
end
function FestivalActivitiesDiceNodeNew:refreshRed()
	local itemCnt = getToolCount(self.itemId)
	self.ui.m_lbItemNum:setString(itemCnt)
	self.ui.m_sprRed:setVisible(itemCnt > 1)
	self.controller:postRedMsg(self.actId)
end

function FestivalActivitiesDiceNodeNew:paySuccess(ref)
	local id = ref and ref:getCString()
	
	if not id then return end
	local para5= CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para5")
	--para5 = "765551,765552,765553"
	local payIds = string.split(para5,",")
	for i = 1, #payIds do
		if id == payIds[i] then
			self:refreshRed()
			break
		end
	end
   
end
function FestivalActivitiesDiceNodeNew:reqData()
	self.diceCtl:reqData(self.actId)
end

function FestivalActivitiesDiceNodeNew:refreshUI()

	local data = self.controller:getData(self.actId)
	
	if data == nil then return end
	self.ui.m_goldTxt:setString(data.gold)

	self:getRewardBack()

    self.itemId = data.itemId
	local itemCnt = getToolCount(data.itemId)
	self.ui.m_lbItemNum:setString(itemCnt)

	self.ui.m_nodeUseItem:removeAllChildren()
	local item = {itemId = data.itemId,type = 0 }
	LibaoCommonFunc.createItemInfoShow(item, self.ui.m_nodeUseItem, 60, nil, nil, nil, true) 
	self.ui.m_nodeUseItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
	self.ui.m_sprRed:setVisible(itemCnt >= 1)
end
function FestivalActivitiesDiceNodeNew:getRewardBack()
	local data = self.controller:getData(self.actId)
	local list = {}
	for k,v in pairs(data.rewards) do
		 local rwdData = GlobalData:call("getCachedRewardData",v.rewardId)
         rwdData = arrayToLuaTable(rwdData)  
         if next(rwdData) == nil then
            table.insert(list,v.rewardId)
         end
	end
	if next(list) ~= nil then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
	end
	self.ui:setTableViewDataSource("m_listView", data.rewardIndexs)
end
function FestivalActivitiesDiceNodeNew:onClickGoto()
	local view = Drequire("game.FestivalActivities.TreasureForest.FestivalActivitiesDiceView"):create(self.actId)
	PopupViewController:addPopupView(view)
end

function FestivalActivitiesDiceNodeNew:onClickReset()
	local data = self.controller:getData(self.actId)
	if not data then
		return
	end
	if data.gold >  GlobalDataCtr.getPlayerGold() then
		LuaController:flyHint("", "", getLang("104912"))
		return
	end
	local text = getLang("670853")
	local function confirmFunc()
		  self.controller:reqReset(self.actId)
	end
	YesNoDialog:show(text, confirmFunc)
end

--点击说明
function FestivalActivitiesDiceNodeNew:onClickDesc()

   if self.help == "" then return end
	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.help ))
	PopupViewController:call("addPopupView", view)
end

function FestivalActivitiesDiceNodeNew:onClickBuyBtn()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create( self.itemId )
	 if view then
		 PopupViewController:call("addPopupView", view)
	 end
 end

return FestivalActivitiesDiceNodeNew