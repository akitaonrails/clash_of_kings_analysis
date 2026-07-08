----------------
---活动制作饺子
----------------
local FestivalActMakeDumplingsLayer = class("FestivalActMakeDumplingsLayer",  cc.Node)

function FestivalActMakeDumplingsLayer:create(viewSize, actId)
    CCLoadSprite:call("loadDynamicResourceByName","makeDumplings_faceNew")
    local view = FestivalActMakeDumplingsLayer.new()
    Drequire("game.activity.RamadanActivity.FestivalActMakeDumplingsLayerNew_ui"):create(view, 0, viewSize)
    view:initBase(actId)
    return view
end

function FestivalActMakeDumplingsLayer:initBase(actId) 

    -- local spine =  utils.createSpineAnimation("sk_yuezhizhufu_lianzi.atlas","yuezhizhufu_lianzi.json")
    -- --m_pNodeEffect
    -- if spine then 
    --     spine:setPositionY(-455)
    --     spine:setAnimation(0, "animation", true)
    --     self.ui.m_pNodeEffect:addChild(spine)
    -- end 
    
    self.actId = actId
    self.MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
    self.MakeController.actId = actId
    self.MakeController.isFirstOpen = false
    self.controller = require("game.activity.RamadanActivity.FestivalActMakeDumplingsCtr").getInstance()
	self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()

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
        if #picList >= 2 and string.isNilOrEmpty(picList[2]) == false then
            local frame = CCLoadSprite:call("getSF", picList[2])
            if frame then
                self.ui.m_sprBg:setSpriteFrame(frame)
            end
        end
    end
    
    ---道具图标
    for i = 1, 3 do
        --下边道具
       self.ui["m_item"..i]:removeAllChildren()

       local data = {itemId = self.controller.items[i], type = 0,num = 0 }       
       LibaoCommonFunc.createItemInfoShow(data, self.ui["m_item"..i], 64, nil, nil, nil, true)
       local bg = self.ui["m_item"..i]:getChildByTag(100)
       if bg then
           bg:setVisible(false)
       end

       ---上边 道具图片
       self.ui["m_itemIcon"..i]:removeAllChildren()
       local iconPic  = CCCommonUtilsForLua:call("getIcon", self.controller.items[i])
       
       local spr = CCLoadSprite:call("createSprite",iconPic)
       spr:setScale(1.2)
       self.ui["m_itemIcon"..i]:addChild(spr)
    end
    self.ui.m_rankNode:setVisible(not CCCommonUtilsForLua:isFunOpenByKey("box_show_rate"))
end

function FestivalActMakeDumplingsLayer:updateRedPt()
    local dotNum = self.MakeController:getRedDotNum(self.actId)
    self.ui.m_sprRedPoint:setVisible(dotNum > 0)
end

function FestivalActMakeDumplingsLayer:updateTime()
    local data = self.MakeController:getData(self.actId)
    local lastTime = data.tasteChangeEndTime - getTimeStamp()
    if lastTime > 0 then       
        self.ui.m_labelTime:setString(getLang("500003") .. format_time(lastTime))
    else
        self.ui.m_labelTime:setString(getLang("500003") .. "00:00:00")       
    end

    -- 41576279=活动倒计时：{0}
    local _, endTime = self.festivalCtl:getActivityStartAndEndTime(self.actId)
    lastTime = endTime - getWorldTime()
    if lastTime > 0 then
        self.ui.m_labelActTime:setString(getLang("41576279", format_time(lastTime)))
    else
        self.ui.m_labelActTime:setString(getLang("41576279", "00:00:00"))
    end
end

function FestivalActMakeDumplingsLayer:onBtnStoreClick()
  --  self:showMakeAni()
    -- local view = Drequire('game.activity.RamadanActivity.FestivalActMakeDumplingsStoreView').create(self.actId)
    -- PopupViewController:addPopupView(view)
end

function FestivalActMakeDumplingsLayer:onBtnStoreClick1()
    
    -- self:showMakeAni()
    local view = Drequire('game.activity.RamadanActivity.FestivalActMakeDumplingsStoreView').create(self.actId)
    PopupViewController:addPopupView(view)
end

function FestivalActMakeDumplingsLayer:onClickMakeBtn()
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

function FestivalActMakeDumplingsLayer:setUpdateTimeTimer(bStart)
	if self.m_entryId then 
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    	self.m_entryId = nil
    end
    if bStart then
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	    self:updateTime(0)
	end
end

function FestivalActMakeDumplingsLayer:makeDumplingsFinish()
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
        dialog = "52665549",para1 = self.controller:getLevel(actData.score), para2 = recipe, isShare = CCCommonUtilsForLua:isFunOpenByKey("open_makeXXX_share"),okFunc = function ( ... )
            self:showMakeAni()
    end}
   
    local successTip = Drequire("game.activity.RamadanActivity.RamadanMakePilafSuccessTipNew"):create(data)
    PopupViewController:call("addPopupView", successTip)
    self:refreshUI()
end

function FestivalActMakeDumplingsLayer:showMakeAni()
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(gtblGoodsId.fakePilaf), "icon") .. ".png"
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    self.ui.rootLayer:addChild(iconSpr)
    local x,y = self.ui.m_cakeStartPot:getPosition()
    local x1,y1 = self.ui.m_cakeStartEnd:getPosition()
    
    iconSpr:setPosition(cc.p(x,y))
    iconSpr:setScale(0.6)

    local s1 = cc.MoveTo:create(0.5, cc.p(x1, y1))
    local s2 = cc.RotateTo:create(0.5, 720)
    local spawn = cc.Spawn:create(s1, s2)
    local func = cc.CallFunc:create(function ( ... )
        iconSpr:removeFromParent()
    end)
    local action = cc.Sequence:create(spawn, func)
    iconSpr:runAction(action)
end

function FestivalActMakeDumplingsLayer:onEnter()
    registerScriptObserver(self, self.makeDumplingsFinish, self.MakeController.DonateItemMsg)
    registerScriptObserver(self, self.refreshUI, self.MakeController.MakeXXXMainDataMsg)
    registerScriptObserver(self, self.updateRedPt, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
    self.MakeController:reqData(self.actId)
end

function FestivalActMakeDumplingsLayer:onExit()
    unregisterScriptObserver(self, self.MakeController.DonateItemMsg)
    unregisterScriptObserver(self, self.MakeController.MakeXXXMainDataMsg)
    unregisterScriptObserver(self,  "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
    unregisterScriptObserver(self, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
    self:setUpdateTimeTimer(false)
    self.isRandomTimeInit = false

    cc.UserDefault:getInstance():setStringForKey( self.controller.localRecipeStr, self.controller:convertToRecipeStr(self.controller.itemRecipeData))
end

function FestivalActMakeDumplingsLayer:onReqHelpMakexxx()
    self.MakeController:reqHelpMakexxx({goodsId = self.curReqGoodsId, dialog1 = "110246", dialog2 = "4249993"})
end

function FestivalActMakeDumplingsLayer:changeTip(itemId,type)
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

function FestivalActMakeDumplingsLayer:refreshUI()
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

function FestivalActMakeDumplingsLayer:onClickBtnGet(pSender, event)
    local tag = tolua.cast(pSender,"cc.Node"):getTag()
    if tag < 1 or tag > 3 then return end
    local itemId = self.controller.items[tag]
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
end

function FestivalActMakeDumplingsLayer:onSubClick(pSender, event)
    local tag = tolua.cast(pSender,"cc.Node"):getTag()
    if tag < 1 or tag > 3 then return end  
    local itemId = self.controller.items[tag]
    if  self.controller.itemRecipeData[itemId] ~=nil then
        self:changeTip(itemId,"sub")
        self.controller.itemRecipeData[itemId] =  math.max(0,self.controller.itemRecipeData[itemId] - 1)
       
        self:refreshUI()
    end  
end

function FestivalActMakeDumplingsLayer:onAddClick(pSender, event)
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

function FestivalActMakeDumplingsLayer:onClickDesc()
    local view = Drequire("game.activity.RamadanActivity.RamadanMakePilafDisplayView"):create(self.actId)
    PopupViewController:call("addPopupView", view)
end

function FestivalActMakeDumplingsLayer:onBtnRankClick()
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesRankListView"):create(self.actId)
    PopupViewController:call("addPopupInView", view)
end

function  FestivalActMakeDumplingsLayer:onClickGetBoxBtn( ... )
    local actData = self.MakeController:getData(self.actId)
    if actData.sendAwardState ~= 1 then
        local data = {title = getLang("681667",actData.maxSendTimes),rewardId = actData.sendAwardId}       
        local view = Drequire('game.FestivalActivities.FestivalActRewardTip'):create(data)
        PopupViewController:addPopupView(view)
        return
    end
    self.controller:reqBoxReward(self.actId)
end

return FestivalActMakeDumplingsLayer