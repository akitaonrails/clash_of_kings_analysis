--拂晓作战活动界面
local FestivalActivitiesRomanceInSkyNode = class("FestivalActivitiesRomanceInSkyNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRomanceInSkyNode_ui"

function FestivalActivitiesRomanceInSkyNode:ctor(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName", "giftBox_face")
	CCLoadSprite:call("loadDynamicResourceByName", "romanceInSky_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self.controller= require("game.FestivalActivities.FestivalActivitiesRomanceInSkyCtr").getInstance()
	self:initBase()
	
end

function FestivalActivitiesRomanceInSkyNode:create(actId, ccb_ui)
	local node = FestivalActivitiesRomanceInSkyNode.new(actId, ccb_ui)
	if node:initNode() then return node end
	return nil
end

function FestivalActivitiesRomanceInSkyNode:initNode( )
	--dump("override me")	
   
	return true
end

function FestivalActivitiesRomanceInSkyNode:initBase()	

		---背景图
	
	local bgpic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	local bgpic = "tianjiang.png"
	local bg = nil
	if CCLoadSprite:call("getSF",bgpic)  then
		bg = CCLoadSprite:createSprite(bgpic)
	else
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
		bg:setScale(0.85)     
	end
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)
    --叹号说明
    local help = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
	--help = "670870;48"
    local desc = string.split(help,";")
    if #desc > 1 then
		self.desc  = getLang(desc[1],unpack(string.split(desc[2],",")))
	else
		-- body
		self.desc = getLang(desc[1])
	end

    self.controller:reqData(self.actId)

    runTimeDelayFunc(self,function ( ... )
    	-- body
    	  self.controller:reqData(self.actId)
    end,30)
end


function FestivalActivitiesRomanceInSkyNode:refreshUI()
	--消耗道具 
   self.ui.m_picNode:removeAllChildren()
   local data = {}
   data.itemId = self.controller.itemId
   data.type = 0		  
   LibaoCommonFunc.createItemInfoShow(data, self.ui.m_picNode, 70, nil, nil, nil, true) 
   self.ui.m_picNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
  
   self.ui.m_btnUse:setEnabled(self.controller.itemCnt > 0)
   self.ui.m_lbItemNum:setString( self.controller.itemCnt)

    --倒计时免费领取按钮
    self.ui.m_btnItemAward:setEnabled(self.controller.itemAwardTime and self.controller.itemAwardTime == 0)
    if self.controller.itemAwardTime and self.controller.itemAwardTime > getTimeStamp() then
        --显示倒计时
         if self.entry then
           self:getScheduler():unscheduleScriptEntry(self.entry)
           self.entry = nil
        end   
       self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
       self:onUpdateTime(dt)
           end, 1, false))
       self:onUpdateTime(0)
    else
        self.ui.m_lbTime:setString(getLang("114213"))
        self.ui.m_btnItemAward:setEnabled(true)
    end 
	
    --刷新消息
    local news = {}
	
	if next(self.controller.news) ~= nil then
		for i,v in ipairs(self.controller.news) do
			local dialog =  v.type == "0" and "670878" or "670877"
			local rwdData = GlobalData:call("getCachedRewardData",v.reward)
			rwdData = arrayToLuaTable(rwdData) 
			
			local itemName = ""
			if next(rwdData) ~= nil then
                itemName = getLang(CCCommonUtilsForLua:call("getPropById",rwdData[1].value.id, "name"))
			end
			local textStr = getLang(dialog,v.name.."#"..v.sid,itemName)
			table.insert(news,{text = textStr})
		end

	end
   
	if self.controller.refreshTime  and self.controller.refreshTime > getTimeStamp() then
        table.insert(news,{dialog = 670876,endTime = self.controller.refreshTime})
	end
   if #news >0 then
	   Drequire("game.FestivalActivities.FestivalActivitiesRomanceInSkyNews"):create({parent = self.ui.m_nodeNews,list = news})
		
	end

   
end
function FestivalActivitiesRomanceInSkyNode:onUpdateTime(dt)
    local leftTime = self.controller.itemAwardTime - getTimeStamp()
    if leftTime > 0 then
        leftTime = self.controller.itemAwardTime - getTimeStamp()
        self.ui.m_lbTime:setString(CC_SECTOA(leftTime))
    else
        if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
			self.entry = nil
		 end   
       
        self.ui.m_lbTime:setString(getLang("114213"))        
        self.ui.m_btnItemAward:setEnabled(true)
    end
end
function FestivalActivitiesRomanceInSkyNode:showTableview()
    local data = self.controller.rewardIdsList	
 
    if next(data) == nil then return end
   
  
    local cell = Drequire("game.FestivalActivities.FestivalActivitiesRomanceInSkyCell")
    local listViewSize = self.ui.m_listNode:getContentSize()
        local function touchFunc(cell)
            cell:touchFunc()
         end

	    local function createFunc(index)  
             return cell:create(data[index+1])
	    end

		local function refreshFunc(cell, index)	  
			
	    	cell:refreshCell(data[index+1],index)           
	    end

	    local function cellSizeFunc(view, index)
	    	local item = data[index+1]
             return item.title ~=nil and cc.size(230,35) or  cc.size(230,70)
        end

	    local function numFunc()
			return #data
	    end

	    self.ui.m_listNode:removeAllChildren()
	
		self.m_tableView = require("game.utility.TableViewExt").new({
		size        = listViewSize,
		direction   = kCCScrollViewDirectionVertical,
		createFunc  = createFunc,
		refreshFunc = refreshFunc,
		numFunc     = numFunc,
		cellSizeFunc = cellSizeFunc,
		touchFunc = touchFunc
	    })
	    self.ui.m_listNode:addChild(self.m_tableView)  
	   
end
function FestivalActivitiesRomanceInSkyNode:paySuccess(ref)
	local id = ref and ref:getCString()
	if not id then
		return
	end
	local idStr = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para6"),",")
	if next(idStr) ~= nil then
		for i = 1, #idStr do
			if id == idStr[i] then
				local itemCnt = getToolCount(self.itemId)
				self.ui.m_lbItemNum:setString(itemCnt)
				self.ui.m_btnUse:setEnabled(itemCnt > 0)
				break
			end
		end
    end

end

function FestivalActivitiesRomanceInSkyNode:onEnter()
	registerScriptObserver(self,self.refreshUI,"FestivalActivitiesRomanceInSkyNode_refreshui")
	registerScriptObserver(self,self.showTableview,"FestivalActivitiesRomanceInSkyNode_refreshTbl")
	registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
	
end

function FestivalActivitiesRomanceInSkyNode:onExit()	
	unregisterScriptObserver(self,"FestivalActivitiesRomanceInSkyNode_refreshui")	
	unregisterScriptObserver(self,"FestivalActivitiesRomanceInSkyNode_refreshTbl")	
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	  if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
	end   
	
end

function FestivalActivitiesRomanceInSkyNode:onClickGo()
	---前往 礼物地点	
	CCCommonUtilsForLua.jumpToTarget(11,self.controller.point)
    self.controller:popMapGiftBoxUnderPopView(self.controller.point)
end
function FestivalActivitiesRomanceInSkyNode:onClickItemAward()
    self.ui.m_btnItemAward:setEnabled(false)
    self.controller:reqGetFree(self.actId)
end


function FestivalActivitiesRomanceInSkyNode:onClickHelp()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create( self.desc)
	PopupViewController:addPopupView(view)
end

function FestivalActivitiesRomanceInSkyNode:onClickGetMore( )
	
    if self.controller.itemId  then 
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.controller.itemId )
		PopupViewController:call("addPopupView", view)
	end
end


return FestivalActivitiesRomanceInSkyNode