----------------
---活动制作饺子
----------------
local FestivalActMakeDumplingsNode = class("FestivalActMakeDumplingsNode", cc.Node)

local default_ccb_ui = "game.activity.RamadanActivity.FestivalActMakeDumplingsNode_ui"

function FestivalActMakeDumplingsNode:ctor(actId, ccb_ui)
    -- dump(ccb_ui, "FestivalActMakeDumplingsNode:ctor+++")
    ccb_ui = ccb_ui or default_ccb_ui
   
    CCLoadSprite:call("loadDynamicResourceByName","Thanksgiving2025_face")
    Drequire(ccb_ui):create(self, 0)
    self.actId = actId
    self:initBase()
end

function FestivalActMakeDumplingsNode:create(actId, ccb_ui)
    local node = FestivalActMakeDumplingsNode.new(actId, ccb_ui)
    if node:initNode() then
        return node
    end
end

function FestivalActMakeDumplingsNode:initNode()
    -- dump("override me")
    return true
end

function FestivalActMakeDumplingsNode:initBase() 

    self.MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
    self.MakeController.actId = self.actId
    self.MakeController.isFirstOpen = false
    self.controller =  require("game.activity.RamadanActivity.FestivalActMakeDumplingsCtr").getInstance()

    local smallCakeId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para15")
    gtblGoodsId.fakePilaf = smallCakeId
    
    --饺子图标
    local smallCakeIcon = CCCommonUtilsForLua:call("getIcon", smallCakeId)   
   
    local frame = CCLoadSprite:call("getSF", smallCakeIcon)
    if frame then 
        self.ui.m_sprSamllCake:setSpriteFrame(frame)
    else
        self.ui.m_sprSamllCake:setSpriteFrame(CCLoadSprite:call("getSF", "dumplings_icon"))
    end

   --背景图
    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
    if string.isNilOrEmpty(pic) == false then
        local picList = string.splitNSep(pic, "|")
        if #picList >= 1 and string.isNilOrEmpty(picList[1]) == false then
            local bgPic = CCLoadSprite:call("getSF",picList[1]) and picList[1] or "activity_ad_beiyong.png"
            local bg = CCLoadSprite:createSprite(bgPic)
            CCCommonUtilsForLua:setSpriteMaxSize(bg, 560, false)
            self.ui.m_bgNode:removeAllChildren()
            self.ui.m_bgNode:addChild(bg)
        end
    end
    ---道具图标
  
    for i = 1, 3 do
        --下边道具
       self.ui["m_item"..i]:removeAllChildren()

       local data = {itemId = self.controller.items[i], type = 0,num = 0 }       
       LibaoCommonFunc.createItemInfoShow(data, self.ui["m_item"..i], 65, nil, nil, nil, true)
       local bg = self.ui["m_item"..i]:getChildByTag(100)
       if bg then
           bg:setVisible(false)
       end

       ---上边 道具图片
       self.ui["m_itemIcon"..i]:removeAllChildren()
       local iconPic  = CCCommonUtilsForLua:call("getIcon", self.controller.items[i])
     
       
       local spr = CCLoadSprite:call("createSprite",iconPic)
       self.ui["m_itemIcon"..i]:addChild(spr)
    end
  
    
    self.ui.m_rankNode:setVisible(not CCCommonUtilsForLua:isFunOpenByKey("box_show_rate"))
end






function FestivalActMakeDumplingsNode:updateRedPt()
    -- local data = self.MakeController:getData(self.actId)
    -- local needRedPt = false
    local dotNum = self.MakeController:getRedDotNum(self.actId)
    self.ui.m_sprRedPoint:setVisible(dotNum > 0)
end



function FestivalActMakeDumplingsNode:updateTime()
    local data = self.MakeController:getData(self.actId)
    local lastTime = data.tasteChangeEndTime - getTimeStamp()
    if lastTime > 0 then       
        self.ui.m_labelTime:setString(getLang("500003") .. format_time(lastTime))
    else
        self.ui.m_labelTime:setString(getLang("500003") .. "00:00:00")       
    end
end



function FestivalActMakeDumplingsNode:onBtnStoreClick()
   
    if self.storeView then
       
        return
    end
    local data = self.MakeController:getData(self.actId)
   -- self:updateRedPt()
    self.storeView = Drequire("game.activity.RamadanActivity.RamadanMakePilafStoreView"):create(self.actId)
    self.ui.m_nodeTop:addChild(self.storeView)
    local size = self.storeView:getContentSize()
    self.storeView:setPosition(-size.width / 2, -size.height)
end
function FestivalActMakeDumplingsNode:onClickMakeBtn()
    for k,v in pairs(self.controller.itemRecipeData) do
        local cnt = getToolCount(k)
        if cnt < v then
            LuaController:flyHint("", "", getLang("681628"))   --材料不够
            return
        end
    end
    self.ui.m_btnmake:setEnabled(false)
    local str = self.controller:convertToRecipeStr(self.controller.itemRecipeData)

     self.MakeController:reqDonateItem(self.actId,  gtblGoodsId.fakePilaf,str)
end

function FestivalActMakeDumplingsNode:setUpdateTimeTimer(bStart)
	if self.m_entryId then 
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    	self.m_entryId = nil
    end
    if bStart then
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	    self:updateTime(0)
	end
end
function FestivalActMakeDumplingsNode: makeDumplingsFinish()

    local actData = self.MakeController:getData(self.actId)
    local levelpicData = self.controller:getLevelPic(actData.score)  
    if levelpicData == nil then return end
     local recipe = ""
     for i = 1, 3 do
        local itemId = self.controller.items[i]
        local itemNum = self.controller.itemRecipeData[itemId]
        if i < 3 then
           recipe = recipe..self.controller.itemRecipeData[itemId]..":"  
       else
           recipe = recipe..self.controller.itemRecipeData[itemId]
        end
        
    end
    
    local shareDesc = getLang("681665",self.controller:getLevel(actData.score),recipe)
    local data = {name = levelpicData[3],levelPic = levelpicData[1],levelBgPic = levelpicData[2],
    dialog = "681665",para1 = self.controller:getLevel(actData.score), para2 = recipe, isShare = CCCommonUtilsForLua:isFunOpenByKey("open_makeXXX_share"),okFunc = function ( ... )
        -- body
        self:showMakeAni()
    end}
   
    local successTip = Drequire("game.activity.RamadanActivity.RamadanMakePilafSuccessTip"):create(data)
    PopupViewController:call("addPopupView", successTip)
    self:refreshUI()
end


function FestivalActMakeDumplingsNode:showMakeAni()
  
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(gtblGoodsId.fakePilaf), "icon") .. ".png"
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
   
    self.ui.m_toCakePosNode:addChild(iconSpr)
    local x,y = self.ui.m_cakeStartPot:getPosition()
   
    iconSpr:setPosition(cc.p(x,y))

    local s1 = cc.MoveTo:create(0.5, cc.p(0, 0))
    local s2 = cc.RotateTo:create(0.5, 720)
    local spawn = cc.Spawn:create(s1, s2)
    local func = cc.CallFunc:create(function ( ... )
        -- body
        iconSpr:removeFromParent()

    end)
    local action = cc.Sequence:create(spawn, funcs)
    iconSpr:runAction(action)
end

function FestivalActMakeDumplingsNode:onEnter()
    -- dump("FestivalActMakeDumplingsNode:onEnter+++")
    
    registerScriptObserver(self, self.makeDumplingsFinish, self.MakeController.DonateItemMsg)
    registerScriptObserver(self, self.refreshUI, self.MakeController.MakeXXXMainDataMsg)
    registerScriptObserver(self, self.updateRedPt, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
    registerScriptObserver(self, self.onFestivalActMainCellTouched, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
    self.MakeController:reqData(self.actId)
    self.MakeController:reqCakeInStore(self.actId)
end

function FestivalActMakeDumplingsNode:onExit()
    -- dump("FestivalActMakeDumplingsNode:onExit+++")
    unregisterScriptObserver(self, self.MakeController.DonateItemMsg)
    unregisterScriptObserver(self, self.MakeController.MakeXXXMainDataMsg)
    unregisterScriptObserver(self,  "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
    unregisterScriptObserver(self, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
    self:setUpdateTimeTimer(false)
    self.isRandomTimeInit = false
    self:onFestivalActMainCellTouched()

    cc.UserDefault:getInstance():setStringForKey( self.controller.localRecipeStr, self.controller:convertToRecipeStr(self.controller.itemRecipeData))
end

function FestivalActMakeDumplingsNode:onFestivalActMainCellTouched()
    -- dump("FestivalActMakeDumplingsNode:onFestivalActMainCellTouched+++")
    if self.storeView then
        -- dump("del storeView+++")
        self.storeView:setVisible(false)
        self.storeView:removeFromParent()
        self.storeView = nil
    end
end

function FestivalActMakeDumplingsNode:onReqHelpMakexxx()
    self.MakeController:reqHelpMakexxx({goodsId = self.curReqGoodsId, dialog1 = "110246", dialog2 = "4249993"})
end


function FestivalActMakeDumplingsNode:changeTip(itemId,type)
  
    local tip =  self.controller:getDonateTip(itemId,type)
    if tip == "" then 
        self.ui.m_nodeTalk:setVisible(false)
        return 
    end   

    self.ui.m_nodeTalk:setVisible(true)
	self.ui.m_talkTip:setString(getLang(tip))
	--适配气泡
	local current_width = self.ui.m_talkTip:getContentSize().width
	if current_width > 380 then
		self.ui.m_talkTip:setDimensions(380,0)
		current_width = 380
	end
	self.ui.m_talkQiPaoSpr:setPreferredSize(cc.size(current_width+30, 64))
	self.ui.m_talkTip:stopAllActions()
	local function laFunc()
        self.ui.m_nodeTalk:setVisible(false)
    end
    local funcall1= cc.CallFunc:create(laFunc)
	self.ui.m_talkTip:runAction(cc.Sequence:create(cc.DelayTime:create(3.0), funcall1))
end

function FestivalActMakeDumplingsNode:refreshUI()
    for i = 1, 3 do
        local itemId = self.controller.items[i]
        local itemNum = self.controller.itemRecipeData[itemId]
        self.ui["m_lbIconNum"..i]:setString(itemNum)
      
        self.ui["m_lbNum"..i]:setString(getToolCount(itemId))        
    end


    ---刷新进度
    local data = self.MakeController:getData(self.actId)
    local curPro = self.controller:getAllDonateBum()
    
    self.ui.m_pLabelPro:setString(curPro .. "/" .. data.maxPro)
    local pro = curPro / data.maxPro
    if pro > 1 then
        pro = 1
    end
    self.ui.m_levelBar:setScaleX(pro)
    self.ui.m_btnmake:setEnabled(pro == 1)

    self:updateRedPt()
    self:setUpdateTimeTimer(true)
  
    --赠送宝箱
    self.ui.m_boxUnable:setVisible(data.sendAwardState == 0)
    self.ui.m_boxOpen:setVisible(data.sendAwardState == 2)
    self.ui.m_boxClose:setVisible(data.sendAwardState == 1 )
    self.ui.m_sprRed:setVisible(data.sendAwardState == 1)
    
    local text = data.sendAwardState == 2 and getLang("9700329") or (data.sendTimes.. "/"..data.maxSendTimes)
    self.ui.m_lbPro:setString(text)

    self.ui.m_boxEffect:setVisible(data.sendAwardState == 1)
end

function FestivalActMakeDumplingsNode:onClickBtnGet(pSender, event)
    local tag = tolua.cast(pSender,"cc.Node"):getTag()
    if tag < 1 or tag > 3 then return end
    local itemId = self.controller.items[tag]
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))

end
function FestivalActMakeDumplingsNode:onSubClick(pSender, event)
    local tag = tolua.cast(pSender,"cc.Node"):getTag()
    if tag < 1 or tag > 3 then return end  
    local itemId = self.controller.items[tag]
    if  self.controller.itemRecipeData[itemId] ~=nil then
        self:changeTip(itemId,"sub")
        self.controller.itemRecipeData[itemId] =  math.max(0,self.controller.itemRecipeData[itemId] - 1)
       
        self:refreshUI()
    end  
  

end

function FestivalActMakeDumplingsNode:onAddClick(pSender, event)
    local tag = tolua.cast(pSender,"cc.Node"):getTag()
    if tag < 1 or tag > 3 then return end
    local itemId = self.controller.items[tag]
    if  self.controller.itemRecipeData[itemId] ~=nil then        
        local data = self.MakeController:getData(self.actId)
        self:changeTip(itemId)
        if self.controller:getAllDonateBum() < data.maxPro then
            self.controller.itemRecipeData[itemId] = self.controller.itemRecipeData[itemId] + 1
        end       
      
        self:refreshUI()
    end   


end

function FestivalActMakeDumplingsNode:onClickDesc()
    local view = Drequire("game.activity.RamadanActivity.RamadanMakePilafDisplayView"):create(self.actId)
    PopupViewController:call("addPopupView", view)
end

function FestivalActMakeDumplingsNode:onBtnRankClick()
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesRankListView"):create(self.actId)
    PopupViewController:call("addPopupInView", view)
end
function  FestivalActMakeDumplingsNode:onClickGetBoxBtn( ... )
    -- body
     local actData = self.MakeController:getData(self.actId)
    if actData.sendAwardState ~= 1 then
        local data = {title = getLang("681667",actData.maxSendTimes),rewardId = actData.sendAwardId}       
        local view = Drequire('game.FestivalActivities.FestivalActRewardTip'):create(data)
        PopupViewController:addPopupView(view)
        return
    end
  
    self.controller:reqBoxReward(self.actId)
end

return FestivalActMakeDumplingsNode
