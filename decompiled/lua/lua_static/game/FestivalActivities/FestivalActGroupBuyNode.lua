---皮肤团购界面
local FestivalActGroupBuyNode = class("FestivalActGroupBuyNode", cc.Layer)
function FestivalActGroupBuyNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName", "FestivalDawnTavern_face")

	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActGroupBuyNode_ui"
	Drequire(ccb_ui):create(self, 0)
    self.controller = require("game.FestivalActivities.FestivalActGroupBuyCtr").getInstance()
   
	self.actId = actId
  
end

function FestivalActGroupBuyNode:create(actId, ccb_ui)
	local node = FestivalActGroupBuyNode.new(actId, ccb_ui)
	if node:initNode() then return node end

end

function FestivalActGroupBuyNode:initNode( )
    self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
    --self.desc = "52044945"
    self.ui.m_btnHelp:setVisible(self.desc ~= "")
    self:addPicture()
    self:addAnimation()
    self.controller:reqData(self.actId)
   
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    self.ui.m_lbPrice:setString(para2)

     --每隔20秒请求一次数据
     self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
         self.controller:reqData(self.actId)
         end, 20, false))
    return true
end
function FestivalActGroupBuyNode:addPicture()
    local actObj = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
    if actObj  then
        actObj:loadActivityRes()       
    end
    --广告图
	local frame = actObj ~= nil and actObj:getAdFrame()  or nil
	local bg = nil
	if frame then		 
		bg = cc.Sprite:createWithSpriteFrame(frame)
		CCCommonUtilsForLua:setSpriteMaxSize(bg, 560, false)
		self.ui.m_bgNode:removeAllChildren()
		self.ui.m_bgNode:addChild(bg)
	end		
end
function FestivalActGroupBuyNode:addAnimation()
    local para1 =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    --para1 = "ChickenDrumstickHouse_face_out;0,-40;0.8"
    local temp = string.split(para1,";")
    if #temp > 1 then
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(temp[1])
        self.ui.m_nodeAni:addChild(avatarShow)
        if temp[2] then
            local pos = string.split(temp[2],",")
            avatarShow:setPosition(ccp(tonumber(pos[1]),tonumber(pos[2])))
        end
        if temp[3] then
            avatarShow:setScale(tonumber(temp[3]))
        end
    end
end
function FestivalActGroupBuyNode:refreshUI(ref)
    if ref then
        local tbl = dictToLuaTable(ref)
		if tbl.activityId ~= self.actId then return end
    end
     local actData = self.controller:getData(self.actId)
     if not actData then return end
    
    self.ui.m_lbPeopleNum:setString(actData.peopleNum)
    --self.ui.m_lbPrice:setString(actData.price)
    self.ui.m_lbDiscountPrice:setString(actData.discountPrice)
    --52044945=立即预定  52044947=支付尾款  52044948=您未参与预定  stage:当前阶段 0 预付款 1 尾款
    local tipdialog = actData.stage == 0 and "52044945" or ( actData.isPayReserved  and "52044947" or "52044948") 
    self.ui.m_lbtip:setString(getLang(tipdialog))
    self.payPrice = actData.stage == 0 and actData.reservePrice or (actData.isPayReserved == false and actData.price or actData.discountPrice)
    self.ui.m_lbPayPrice:setString(self.payPrice) 
    self.ui.m_btnPay:setEnabled((actData.stage == 0 and actData.isPayReserved == false) or actData.stage == 1 and actData.isPay == false)

end

function FestivalActGroupBuyNode:onClickDetailBtn( ... )
	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.desc))
	PopupViewController:addPopupView(view)
	
end
function FestivalActGroupBuyNode:onClickPay()
    local actData = self.controller:getData(self.actId)
    if not actData then return end
    local myDiamond = PlayerInfoController:getCrystalGold()
    if self.payPrice > myDiamond then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
        PopupViewController:call("addPopupView", view)
        return
    end
    if actData.stage == 0 then
        local text = getLang("52044946", actData.reservePrice)
        local function confirmFunc()
              self.ui.m_btnPay:setEnabled(false)
              self.controller:reqReserve(self.actId)
        end
        YesNoDialog:show(text, confirmFunc)
    else
        self.ui.m_btnPay:setEnabled(false)
        self.controller:reqPay(self.actId)
    end
end
function FestivalActGroupBuyNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA") 
end
function FestivalActGroupBuyNode:onExit( )
   unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
   if self.entry1 then
    self:getScheduler():unscheduleScriptEntry(self.entry1)
    self.entry1 = nil
   end
end
return FestivalActGroupBuyNode