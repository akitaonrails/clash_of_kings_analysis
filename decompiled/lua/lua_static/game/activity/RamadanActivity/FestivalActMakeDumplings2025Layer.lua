----------------
---活动制作饺子
----------------


 
local DumplingsCell = class("DumplingsCell",  cc.Node)

local FestivalActMakeDumplings2025Layer = class("FestivalActMakeDumplings2025Layer",  cc.Node)

local effectPos = {
    ccp(44,8),
    ccp(82,-14),
    ccp(123,-29),
    ccp(164,-39),
    ccp(200,-40),
    ccp(240,-37),
    ccp(279,-27),
    ccp(318,-11),
    ccp(356,12),
}
function FestivalActMakeDumplings2025Layer:create(viewSize, actId)
    CCLoadSprite:call("loadDynamicResourceByName","Thanksgiving2025_face")
    local view = FestivalActMakeDumplings2025Layer.new()
    Drequire("game.activity.RamadanActivity.FestivalActMakeDumplings2025Layer_ui"):create(view, 0, viewSize)
    view:initBase(actId)
    return view
end

function FestivalActMakeDumplings2025Layer:initBase(actId) 


    
    self.actId = actId
    self.MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
    self.MakeController.actId = actId
    self.MakeController.isFirstOpen = false
    self.controller = require("game.activity.RamadanActivity.FestivalActMakeDumplingsCtr").getInstance()
	self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()

    local smallCakeId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para15")
    gtblGoodsId.fakePilaf = smallCakeId
    
 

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
    tolua.cast(self.ui.m_levelBar, "cc.ClippingRectangleNode")

   
    -- local params = {}
    -- params.tblParticles ={"skytree_juanxian_lizi.plist"}
    -- params.tblPositions = {cc.p(0,0)}
    -- params.isCreateNewParNode = true
    -- params.scale = 2
    self.ani  = utils.createSpineAnimation("sk_Thanksgiving2025_effect.atlas", "sk_Thanksgiving2025_effect.json")
    if self.ani then
         self.ani:setAnimation(0, "animation",true)
         self.ui.m_pNodeEffect:addChild(self.ani)
    end 

    local huoji  = utils.createSpineAnimation("sk_Thanksgiving2025_huoji.atlas", "sk_Thanksgiving2025_huoji.json")
    if huoji then
         huoji:setAnimation(0, "animation",true)
         self.ui.m_pNodeHuoJi:addChild(huoji)
    end 

   
    
    self.isShortView = getWinSize().height  <= 1200
   self:initItmeNode()

   

   if self.isShortView then 
      self.ui.m_btnmake:setPositionY(-1100)
   end 
end

function FestivalActMakeDumplings2025Layer:initItmeNode()
    self.itemsCell = {}
    local idx = 0
    local callback = function(itemId,isSub)
         if  isSub then 
              self:changeTip(itemId,"sub")
         else 
            self:changeTip(itemId)
         end 

         self:refreshUI()
         
    end 
    for k,v in pairs(self.controller.items)  do 
        
        local cell =  DumplingsCell:create(v,callback)
         self.itemsCell[v] = cell 
         local  y = self.isShortView and  -80 or -100
         cell:setPosition(ccp(-320, y -idx * 110))
         self.ui.m_pNodeItem:addChild(cell)
         
         idx = idx + 1
    end 
end 
function FestivalActMakeDumplings2025Layer:updateRedPt()
    local dotNum = self.MakeController:getRedDotNum(self.actId)
    self.ui.m_sprRedPoint:setVisible(dotNum > 0)
end

function FestivalActMakeDumplings2025Layer:updateTime()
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

function FestivalActMakeDumplings2025Layer:onBtnStoreClick()
  --  self:showMakeAni()
    -- local view = Drequire('game.activity.RamadanActivity.FestivalActMakeDumplingsStoreView').create(self.actId)
    -- PopupViewController:addPopupView(view)
end

function FestivalActMakeDumplings2025Layer:onBtnStoreClick1()
    
    -- self:showMakeAni()
    local view = Drequire('game.activity.RamadanActivity.FestivalActMakeDumplingsStoreView').create(self.actId)
    PopupViewController:addPopupView(view)
end

function FestivalActMakeDumplings2025Layer:onClickMakeBtn()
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

function FestivalActMakeDumplings2025Layer:setUpdateTimeTimer(bStart)
	if self.m_entryId then 
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    	self.m_entryId = nil
    end
    if bStart then
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	    self:updateTime(0)
	end
end

function FestivalActMakeDumplings2025Layer:makeDumplingsFinish()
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

function FestivalActMakeDumplings2025Layer:showMakeAni()
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(gtblGoodsId.fakePilaf), "icon") .. ".png"
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    iconSpr:setAnchorPoint(ccp(0.5,0.5))
    iconSpr:setScale(0.2)
    self.ui.rootLayer:addChild(iconSpr)
    local x,y = self.ui.m_cakeStartPot:getPosition()
    local x1,y1 = self.ui.m_cakeStartEnd:getPosition()
    
    iconSpr:setPosition(cc.p(x,y))


    local s1 = cc.MoveTo:create(0.5, cc.p(x1, y1))
    local s2 = cc.RotateTo:create(0.5, 720)
    local spawn = cc.Spawn:create(s1, s2)
    local func = cc.CallFunc:create(function ( ... )
        iconSpr:removeFromParent()
    end)
    local action = cc.Sequence:create(spawn, func)
    iconSpr:runAction(action)
end

function FestivalActMakeDumplings2025Layer:onEnter()
    registerScriptObserver(self, self.makeDumplingsFinish, self.MakeController.DonateItemMsg)
    registerScriptObserver(self, self.refreshUI, self.MakeController.MakeXXXMainDataMsg)
    registerScriptObserver(self, self.updateRedPt, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
    self.MakeController:reqData(self.actId)
end

function FestivalActMakeDumplings2025Layer:onExit()
    unregisterScriptObserver(self, self.MakeController.DonateItemMsg)
    unregisterScriptObserver(self, self.MakeController.MakeXXXMainDataMsg)
    unregisterScriptObserver(self,  "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
    unregisterScriptObserver(self, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
    self:setUpdateTimeTimer(false)
    self.isRandomTimeInit = false

    cc.UserDefault:getInstance():setStringForKey( self.controller.localRecipeStr, self.controller:convertToRecipeStr(self.controller.itemRecipeData))
end

function FestivalActMakeDumplings2025Layer:onReqHelpMakexxx()
    self.MakeController:reqHelpMakexxx({goodsId = self.curReqGoodsId, dialog1 = "110246", dialog2 = "4249993"})
end

function FestivalActMakeDumplings2025Layer:changeTip(itemId,type)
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
	self.ui.m_talkQiPaoSpr:setPreferredSize(cc.size(current_width+30, 96))
	self.ui.m_talkTip:stopAllActions()
	local function laFunc()
        self.ui.m_nodeTalk:setVisible(false)
    end
    local funcall1= cc.CallFunc:create(laFunc)
	self.ui.m_talkTip:runAction(cc.Sequence:create(cc.DelayTime:create(3.0), funcall1))
end

function FestivalActMakeDumplings2025Layer:refreshUI()
     
    for key, value in pairs(self.itemsCell) do
        -- body
        value:refreshCell()
    end
    ---刷新进度
    local data = self.MakeController:getData(self.actId)
    local curPro = self.controller:getAllDonateBum()
    
    self.ui.m_pLabelPro:setString(curPro .. "/" .. data.maxPro)
    local pro = curPro / data.maxPro
    if pro > 1 then
        pro = 1
    end
    
     if  pro == 0 or pro == 1 then 
        self.ui.m_pNodeEffect:setVisible(false)
     else 
         self.ui.m_pNodeEffect:setVisible(true)
         self.ui.m_pNodeEffect:setPosition(effectPos[curPro])
     end 
    local rect = self.ui.m_levelBar:getClippingRegion()
	 rect.width = 390 * pro
	 self.ui.m_levelBar:setClippingRegion(rect)  

    --self.ui.m_levelBar:setScaleX(pro)
    self.ui.m_btnmake:setEnabled(pro == 1)

    self:updateRedPt()
    self:setUpdateTimeTimer(true)
  
    --赠送宝箱
    self.ui.m_boxUnable:setVisible(data.sendAwardState == 0)
    self.ui.m_boxOpen:setVisible(data.sendAwardState == 2)
    self.ui.m_boxClose:setVisible(data.sendAwardState == 1 )
    self.ui.m_sprRed:setVisible(data.sendAwardState == 1)
    
    	CCCommonUtilsForLua:call("setSpriteGray",self.ui.m_boxOpen, true)
    -- self.ui.m_boxClose:setVisible(true )
    -- self.ui.m_boxUnable:setVisible(false)
    -- self.ui.m_boxOpen:setVisible(false )
    
    if data.sendAwardState == 1 then 
         self:stopLoopChestAnim(self.ui.m_boxClose,true)
         self:playLoopChestShakeAnim(self.ui.m_boxClose,1,3)
    else 
          self:stopLoopChestAnim(self.ui.m_boxClose,true)
    end 
    

    local text = data.sendAwardState == 2 and getLang("9700329") or (data.sendTimes.. "/"..data.maxSendTimes)
    self.ui.m_lbPro:setString(text)

    self.ui.m_boxEffect:setVisible(data.sendAwardState == 1)
end


function FestivalActMakeDumplings2025Layer:stopLoopChestAnim(chestSprite, loopAnim)
    if chestSprite and loopAnim then
        chestSprite:stopAllActions()
        -- 最终恢复初始状态
        local initRotation = 0  -- 可根据实际初始状态调整
        local initScale = 0.9
        local initPos = cc.p(chestSprite:getPosition())  -- 假设位置不变
        chestSprite:setRotation(initRotation)
        chestSprite:setScale(initScale)
        chestSprite:setPosition(initPos)
    end
end

function FestivalActMakeDumplings2025Layer:playLoopChestShakeAnim(chestSprite, shakeWaitTime, loopInterval)
    -- 参数校验与默认值
    if not chestSprite or not chestSprite:isVisible() then
        print("错误：宝箱精灵为空或不可见")
        return nil
    end
    shakeWaitTime = shakeWaitTime or 1.0  -- 动画内部等待时间（默认1秒）
    loopInterval = loopInterval or 3.0    -- 循环间隔（默认3秒）
    shakeWaitTime = math.max(0.3, math.min(shakeWaitTime, 3.0))
    loopInterval = math.max(1.0, math.min(loopInterval, 10.0))  -- 限制间隔范围

    -- 记录初始状态（用于每次循环前恢复）
    local initRotation = chestSprite:getRotation()  -- 初始旋转角度
    local initScaleX, initScaleY = chestSprite:getScaleX(), chestSprite:getScaleY()  -- 初始缩放
    local initPos = cc.p(chestSprite:getPosition())  -- 初始位置

    -- 1. 定义单次晃动动画（复用之前的核心逻辑，无缓动）
    local function createSingleShakeAnim()
        -- 动画参数
        local lightAngleStep = 2    -- 轻微晃动角度增量
        local lightTime = 0.3       -- 轻微晃动单步时间
        local heavyAngle = 10       -- 剧烈晃动角度
        local heavyTime = 0.15      -- 剧烈晃动单步时间

        -- 阶段1：轻微晃动（角度递增）
        local lightActions = {}
        for i = 1, 3 do
            local angle = lightAngleStep * i
            table.insert(lightActions, cc.RotateTo:create(lightTime, angle))
            table.insert(lightActions, cc.RotateTo:create(lightTime, -angle))
        end
        table.insert(lightActions, cc.RotateTo:create(lightTime/2, 0))
        local lightSeq = cc.Sequence:create(lightActions)

        -- 阶段2：动画内部等待
        local wait = cc.DelayTime:create(shakeWaitTime)

        -- 阶段3：剧烈晃动
        local heavyActions = {}
        for i = 1, 5 do
            table.insert(heavyActions, cc.RotateTo:create(heavyTime, heavyAngle))
            table.insert(heavyActions, cc.RotateTo:create(heavyTime, -heavyAngle))
        end
        table.insert(heavyActions, cc.RotateTo:create(heavyTime/2, 0))
        local heavySeq = cc.Sequence:create(heavyActions)

        -- 阶段4：弹开动作
        local popUp = cc.Spawn:create(
            cc.ScaleTo:create(0.2, 0.99),
            cc.MoveBy:create(0.2, cc.p(0, 15))
        )
        local popDown = cc.Spawn:create(
            cc.ScaleTo:create(0.15, 0.945),
            cc.MoveBy:create(0.15, cc.p(0, -15))
        )
        local finalSeq = cc.Sequence:create(popUp, popDown)

        -- 单次动画序列
        return cc.Sequence:create(lightSeq, wait, heavySeq, finalSeq)
    end

    -- 2. 每次循环前恢复初始状态（关键：避免状态叠加）
    local resetState = cc.CallFunc:create(function()
        chestSprite:setRotation(initRotation)
        chestSprite:setScaleX(initScaleX)
        chestSprite:setScaleY(initScaleY)
        chestSprite:setPosition(initPos)
    end)

    -- 3. 定义循环单元：恢复状态 → 单次动画 → 等待N秒（循环间隔）
    local singleLoop = cc.Sequence:create(
        resetState,                  -- 恢复初始状态
        createSingleShakeAnim(),     -- 执行一次完整晃动动画
        cc.DelayTime:create(loopInterval)  -- 等待N秒后开始下一次循环
    )

    -- 4. 无限循环
    local loopAnim = cc.RepeatForever:create(singleLoop)
    chestSprite:runAction(loopAnim)

    return loopAnim  -- 返回循环动画对象，用于停止
end

function FestivalActMakeDumplings2025Layer:onClickDesc()
    local view = Drequire("game.activity.RamadanActivity.RamadanMakePilafDisplayView"):create(self.actId)
    PopupViewController:call("addPopupView", view)
end

function FestivalActMakeDumplings2025Layer:onBtnRankClick()
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesRankListView"):create(self.actId)
    PopupViewController:call("addPopupInView", view)
end

function  FestivalActMakeDumplings2025Layer:onClickGetBoxBtn( ... )
    local actData = self.MakeController:getData(self.actId)
    if actData.sendAwardState ~= 1 then
        local data = {title = getLang("681667",actData.maxSendTimes),rewardId = actData.sendAwardId}       
        local view = Drequire('game.FestivalActivities.FestivalActRewardTip'):create(data)
        PopupViewController:addPopupView(view)
        return
    end
    self.controller:reqBoxReward(self.actId)
end


----------------------------------------DumplingsCell------------------------------------------------
function DumplingsCell:create(itemId,callback)
    local view = DumplingsCell:new()
    utils.getExtendClass("Template_ui"):create(view, "DumplingsCell.ccbi", 0, nil, true, {"onSubClick","onAddClick","onButtonObtain"})
    if view:initView(itemId,callback) then
        return view
    end

    return nil
end


function DumplingsCell:initView(itemId,callback)
 --   self:initTouchHandle()

    self.controller = require("game.activity.RamadanActivity.FestivalActMakeDumplingsCtr").getInstance()
   
    self.MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
    self.actId =  self.MakeController.actId 

    self.callback = callback
    self.itemId = itemId
    local data = {itemId = self.itemId, type = 0,num = 0 }       
    LibaoCommonFunc.createItemInfoShow(data, self.ui.m_pNodeIcon, 156, nil, nil, nil, true)
    local bg = self.ui.m_pNodeIcon:getChildByTag(100)
    if bg then
        bg:setVisible(false)
    end
    
    
	--self:setConstTime(params)
    self:refreshCell()
    return true
end

function DumplingsCell:refreshCell()
      
    self.ui.m_pLabelNum:setString(getLang("53119971",getToolCount(self.itemId)))
    local name = utils.getItemNameByItemId(self.itemId)
    self.ui.m_pLabelName:setString(name)
    
  
    local itemNum = self.controller.itemRecipeData[self.itemId]
    self.ui.m_lbIconNum:setString(itemNum)

   return true
end

function DumplingsCell:onSubClick()
    
    if  self.controller.itemRecipeData[self.itemId] ~=nil then
        self.controller.itemRecipeData[self.itemId] =  math.max(0,self.controller.itemRecipeData[self.itemId] - 1)
        self.callback(self.itemId,true)
        self.ui.m_lbIconNum:setString(self.controller.itemRecipeData[self.itemId])
    end  
end 
function DumplingsCell:onAddClick()
    
   --  getToolCount(self.itemId)
    
    if  self.controller.itemRecipeData[self.itemId] ~=nil then   

        local data = self.MakeController:getData(self.actId)
        
        if self.controller:getAllDonateBum() < data.maxPro then
            self.controller.itemRecipeData[self.itemId] = self.controller.itemRecipeData[self.itemId] + 1
            self.callback(self.itemId)
            self.ui.m_lbIconNum:setString(self.controller.itemRecipeData[self.itemId])
        end       
        
    end   

end 
function DumplingsCell:onButtonObtain()
     local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.itemId))
end 
function DumplingsCell:initTouchHandle()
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

function DumplingsCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.itmeBg, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function DumplingsCell:onTouchEnded(x, y)  
    
  
  

end



return FestivalActMakeDumplings2025Layer