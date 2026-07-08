--宠物契约合成界面
local NCPetGuideCtl = require('game.NightCity.nightPet.NCPetGuide.NCPetGuideCtl').getInstance()
local NCPetConTractView = class("NCPetConTractView", PopupBaseView)
local PROGRESS_WIDTH= 355
function NCPetConTractView:create()
    local view = NCPetConTractView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "NightPet_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPetExt_face")
    Drequire("game.NightCity.nightPet.NCPetConTract.NCPetConTractView_ui"):create(view, 1)
    if view:initView() then return view end
end

function NCPetConTractView:ctor()
   self.ctrl = require("game.NightCity.nightPet.NCPetConTract.NCPetConTractCtl").getInstance()
   local NCPetConTractCallCtl = require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl").getInstance()
   self.rewardData = NCPetConTractCallCtl.rewardPool
   self.curSelecteNum = 1
   self.curSelectItemId = ""
end

function NCPetConTractView:initView()
    self.ui.m_titleTxt:setString(getLang("52236983"))
    tolua.cast(self.ui.m_progress, "cc.ClippingRectangleNode")
    --创建滑动条
    self.selectNode = Drequire("game.NightCity.nightPet.NCPetConTract.NCPetConTractBatchSelect"):create({sliderBg = "mochong_load_bg_1.png",sliderPogressPic ="xunlian_slider.png",
     sliderThumbPic = "qiyue_amounts_btn.png",editBg = "qiyue_amounts_bg.png",maxNum = 1 ,minNum = 0, changeVCallback = function (num)
        self.curSelecteNum = num
        local composeData = self.ctrl.composeData[ self.curSelectItemId]
        if not composeData then return end
        self:refreshFreeSliderNum(composeData)
     end
   },"NCPetConTractBatchSelect.ccbi")

   if  self.selectNode then
       self.ui.m_nodeBatch:addChild( self.selectNode)
   end
   
   self.ctrl:reqData()
   return true
end
function NCPetConTractView:setAni(aniName,isRepeat)
    --添加动画
   
    if not  self.ani then
        self.ani = utils.createSpine( 'NightPetSpine' )
        if  self.ani then
            self.ui.m_nodeAni:removeAllChildren()
            self.ui.m_nodeAni:addChild( self.ani)
            local function animationCallBack(event)
                if  event ~= nil and  event.animation == "animation_3_end" then
                    --self.ani:setAnimation(0, "animation_3_loop", true)
                    self:refreshUI()
                end
            end
            self.ani:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
        end
    end
    if isRepeat == nil then
        isRepeat = true
    end
   
    if self.ani then
        self.ani:setAnimation(0, aniName, isRepeat)
    end
   
    if self.par then
        self.par:setVisible(false)
    end
    if aniName == "animation_2_loop" then
        --添加栗子
        if not self.par then
            local params = {}
            params.tblParticles ={"stoneofcontract_lizi1.plist","stoneofcontract_lizi2.plist","stoneofcontract_lizi3.plist"}
            params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
            params.isCreateNewParNode = true
            params.scale =1
            self.par = createParticlesNode(params)
            self.par:setPosition(cc.p(-12,100))
            self.ui.m_nodeAni:addChild(self.par)
        end
        self.par:setVisible(true)
    end
end

function NCPetConTractView:test()
    self.ctrl.composeData = {}
    self.ctrl.itemIds ={}
   local itemid = {"214240","214241","214242","214243","214244","214245"}
   for i,v in ipairs(itemid) do
      local data = {state = 2,composeTime =10,composeNum = 2,startTime = getTimeStamp()-2,unlockType = "1",unlockParam = {1},unlockDialog = "52237032",limitNum = 10}
      data.useData = {{itemId = "1",need = 10},{itemId = "2",need = 10}}
      self.ctrl.composeData[v] = data
      self.ctrl.itemIds[i] = v
    end
   self:createArcTB()
end
function NCPetConTractView:createArcTB()
    --物品弧形列表
    if not self.arcTB then
        local viewSize = self.ui.m_nodeItems:getContentSize()
        local callback = function (itemId,isTouch)
            self.curSelectItemId = itemId
            self:refreshUI()
        end
        self:sortItemIds()
        self.arcTB = Drequire("game.NightCity.nightPet.NCPetConTract.NCPetConTractScrollView"):create(viewSize,self.ctrl.itemIds,callback)
        self.ui.m_nodeItems:addChild( self.arcTB)
        self:playFirstUnlockEffects()
    end
       
end
function NCPetConTractView:sortItemIds()
   
     table.sort(self.ctrl.itemIds,function (a,b)
         local dataA =  self.ctrl.composeData[a]
         local dataB =  self.ctrl.composeData[b]
         local stateA = dataA.state
         local stateB = dataB.state
          
         if stateA == stateB and stateA == ITEM_COMPOSE_STATE.COMPOSE then
            local isFinishA,_ = self.ctrl:isComposeFinish(dataA)
            local isFinishB,_ = self.ctrl:isComposeFinish(dataB)
            isFinishA = isFinishA ==  true and 1 or 0
            isFinishB = isFinishB ==  true and 1 or 0
            return isFinishA > isFinishB
         elseif  stateA == stateB then
            return a < b
         else
            return stateA > stateB
         end
     end)
     --数据右移一位
    local len = #self.ctrl.itemIds
    local temp = self.ctrl.itemIds[len]
  
    for i = len,1,-1 do
        if i > 1 then
            self.ctrl.itemIds[i] = self.ctrl.itemIds[i-1]
        else
            self.ctrl.itemIds[i] = temp
        end
    end
end
function NCPetConTractView:refreshUI()
    local composeData = self.ctrl.composeData[ self.curSelectItemId]
    if not composeData then return end
    --奖励
    if not table.isNilOrEmpty(self.rewardData) and self.rewardData[self.curSelectItemId]then
        local reward = self.rewardData[self.curSelectItemId].rewards[1]
        self.ui:setTableViewDataSource("m_tbReward", reward)
    end
    local icon =  CCCommonUtilsForLua:call("getPropByIdGroup","goods", self.curSelectItemId,"icon")
    self.ui.m_sprSelectItem:setSpriteFrame( CCLoadSprite:call("getSF",  icon.."_1.png"))
    self.ui.m_sprSelectItem:setVisible(true)
    --下半部分
    self.ui.m_nodeLock:setVisible(composeData.state == ITEM_COMPOSE_STATE.LOCK)
    self.ui.m_nodeFree:setVisible(composeData.state == ITEM_COMPOSE_STATE.FREE)
    self.ui.m_nodeCompose:setVisible(composeData.state >= ITEM_COMPOSE_STATE.COMPOSE)
    self.ui.m_lbItemNum:setString(getLang("52237119",getToolCount(self.curSelectItemId)))
    local name =  CCCommonUtilsForLua:call("getPropByIdGroup","goods",self.curSelectItemId,"name")
    self.ui.m_lbItemTitle:setString(getLang(name))
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    if composeData.state == ITEM_COMPOSE_STATE.LOCK then
       self:refreshLockState(composeData)
    elseif composeData.state == ITEM_COMPOSE_STATE.FREE then
        self:refreshFreeState(composeData)
    elseif composeData.state == ITEM_COMPOSE_STATE.COMPOSE then
        self:refreshComposeState(composeData)
    end
end

function NCPetConTractView:playFirstUnlockEffects()
    if not self.arcTB then
        return
    end
    -- 契约控制层在解析数据时记录首次解锁的石头，这里在石头列表创建完后统一播特效。
    local itemIds = self.ctrl:consumeFirstUnlockItemIds()
    if table.isNilOrEmpty(itemIds) then
        return
    end
    self.arcTB:showUnlockEffectByItemIds(itemIds)
end
--解锁条件
function NCPetConTractView:getConditionFinish(info)
    local unlockParam = info.unlockParam
    local textFomat1 = "<s 18><c 9aa7c4ff>"
    local textFomat2 = "<c ff0000ff>"
    local textFomat3 = "<c 00ff00ff>"
    local text = ""
    local textFomat = ""
    if info.unlockType == "1" then
        --永夜堡等级
        local buildInfo = NCFunBuildController:getInstance():getBuildInfoByBuildingkey(FUN_NC_BUILD_MAIN_ID)
        local level = buildInfo:getProperty('level')
        textFomat = level >= tonumber(unlockParam[1]) and textFomat3 or textFomat2
        text = textFomat1..getLang(info.unlockDialog,textFomat..unlockParam[1]..textFomat1)
        return level >= tonumber(unlockParam[1]),text
    elseif info.unlockType == "2"  then
        local index = 0
     
        local petModel = NCPetController:getInstance():getPetModel()
        local ownPetData = petModel:getPetData()
        for k,v in pairs(ownPetData) do
            if tonumber(v.level) >= tonumber(unlockParam[1]) then
                index = index + 1
            end
        end
       
        textFomat = index >= tonumber(unlockParam[2]) and textFomat3 or textFomat2
        text = textFomat1..getLang(info.unlockDialog,unlockParam[1],textFomat..unlockParam[2]..textFomat1)
        return index >= tonumber(unlockParam[2]),text
    end
end
function NCPetConTractView:refreshLockState(info)
    local isConditionFinish ,text = self:getConditionFinish(info)
    local tempLb = cc.Label:createWithSystemFont(getLang(info.unlockDialog,unpack(info.unlockParam)), "Helvetica", 18)
    local width = tempLb:getContentSize().width
    width = width > 305 and 305 or width
    local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
    self.ui.m_nodeLockDesc:removeAllChildren()
    self.ui.m_nodeLockDesc:addChild(contentLabel)

    self.ui.m_btnUnlock:setEnabled(isConditionFinish)
    self:setAni("animation_1_static") 
end
function NCPetConTractView:refreshFreeState(info)
    --刷新滑动条
    self.curSelecteNum = 1
    if self.selectNode then
       self.selectNode:refreshData({maxNum = info.limitNum,curNum = self.curSelecteNum})
    end
    local composingItem = self.ctrl:getComposingItemId()
    self.ui.m_btnOneClick:setEnabled(composingItem == "")
    self.ui.m_btnCompose:setEnabled(composingItem == "")
    self.ui.m_lbTip:setVisible(composingItem ~= "")
    
    self:refreshFreeSliderNum(info)
    self:setAni("animation_1_static") 
end
function NCPetConTractView:refreshFreeSliderNum(info)
       self.ui.m_lbAllTime:setString(format_time(info.composeTime * self.curSelecteNum))
       local composingItem = self.ctrl:getComposingItemId()
       for i,v in ipairs(info.useData) do
        v.copyNum = self.curSelecteNum 
    end
    
    self.ui:setTableViewDataSource("m_tbUse", info.useData)
end

--刷新完成状态
function NCPetConTractView:refreshFinishState(info)
  
   CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnStopOrFinish,getLang("9700362"))
   self.ui.m_lbTime:setString("")
   self.ui.m_lb6:setString("")
   local rect = self.ui.m_progress:getClippingRegion()
   rect.width =  PROGRESS_WIDTH
   self.ui.m_progress:setClippingRegion(rect)
   self.ui.m_proLiuguang:setVisible(false)
  
   --添加已完成动画
   self.ui.m_sprSelectItem:setOpacity(255)
   self:setAni("animation_2_loop")
end
--刷新合成状态
function NCPetConTractView:refreshComposeState(info)
    self.ui.m_btnStopOrFinish:setEnabled(true)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnStopOrFinish,getLang("52237031"))
    local isFinish,finishNum = self.ctrl:isComposeFinish(info)
    if not isFinish then
        local endTime = (finishNum + 1) * info.composeTime 
        --开启倒计时
        if not self.entry then
            self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                self:updateTime(dt)
            end, 1, false))
            self:updateTime(0)
        end
        --合成中动画
        self:setAni("animation_3_loop",true)
    else
       self:refreshFinishState(info)
    end
    self.ui.m_lbCompose1:setString(getLang("52802807"))
    self.ui.m_lbCompose2:setPositionX(self.ui.m_lbCompose1:getPositionX() + self.ui.m_lbCompose1:getContentSize().width +2)
    self.ui.m_lbCompose2:setString(finishNum.."/"..info.composeNum)
  
end

function  NCPetConTractView:updateTime(dt)
    local info = self.ctrl.composeData[self.curSelectItemId]
    if not info then return end
    local isFinish,finishNum =self.ctrl:isComposeFinish(info)
    self.ui.m_lbCompose1:setString(getLang("52802807"))
    self.ui.m_lbCompose2:setPositionX(self.ui.m_lbCompose1:getPositionX() + self.ui.m_lbCompose1:getContentSize().width +2)
    self.ui.m_lbCompose2:setString(finishNum.."/"..info.composeNum)
   -- local finishNum = math.floor((getTimeStamp() - info.startTime) /info.composeTime) 
    if not isFinish then
        local startTime = finishNum * info.composeTime + info.startTime
        local leftTime = startTime + info.composeTime - getTimeStamp()
        if leftTime > 0 then 
            self.ui.m_lbTime:setString(format_time(leftTime))
            local rect = self.ui.m_progress:getClippingRegion()
            rect.width = (getTimeStamp() - startTime )/info.composeTime * PROGRESS_WIDTH
            self.ui.m_progress:setClippingRegion(rect)
            self.ui.m_proLiuguang:setVisible(rect.width > 5 and rect.width <= 340)
            local x = self.ui.m_progress:getPositionX()
            self.ui.m_proLiuguang:setPositionX(x + rect.width)
        end
        local opacity = 120 + (255-120)*(1 - leftTime/info.composeTime)
        --刷新石头透明度
        self.ui.m_sprSelectItem:setOpacity(opacity)
    else
        --合成结束动画，播完后 刷新完成状态
        self:setAni("animation_3_end",false)
        --self:refreshFinishState(info)
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    end
end

--合成
function NCPetConTractView:onClickBtnCompose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local info = self.ctrl.composeData[self.curSelectItemId]
    if not info then return end
    if self.ctrl:isAllRCEnough(info.useData,self.curSelecteNum) then
        --合成开始动画
        self:setAni("animation_3",false)
        self.ctrl:reqCompose(self.curSelectItemId,self.curSelecteNum,info.composeId)
    else
        --提示资源不足
        LuaController:flyHint("", "", getLang("102197")) 
    end
end
--一键合成
function NCPetConTractView:onClickBtnOneClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local info = self.ctrl.composeData[self.curSelectItemId]
    if not info then return end
    local num = self.ctrl:getMaxComposeNum(info.useData)
    num = math.min(num,info.limitNum)
    if num > 0 then
        self.ctrl:reqCompose(self.curSelectItemId,num,info.composeId)
    else
         --提示资源不足
         LuaController:flyHint("", "", getLang("102197")) 
    end
end

--合成 停止 or 完成
function NCPetConTractView:onClickBtnStopOrFinish()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local info = self.ctrl.composeData[self.curSelectItemId]
    if not info then return end
    if info.state < ITEM_COMPOSE_STATE.COMPOSE then return end
    local isFinish,finishNum =  self.ctrl:isComposeFinish(info)
    if not isFinish then
        local data = { descText = getLang("52237124",finishNum),btnCallBack = function ()
            --终止二次确认
            self.ui.m_btnStopOrFinish:setEnabled(false)
            self.ctrl:reqStop(self.curSelectItemId,finishNum,info.composeId)
      end}
      local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"FestivalActConfimView.ccbi")
      PopupViewController:call("addPopupView", view)
    else
        self.ui.m_btnStopOrFinish:setEnabled(false)
        self.ctrl:reqFinish(self.curSelectItemId,info.composeId)
    end
end

function NCPetConTractView:onClickHelp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang("52237128"),  {title = getLang("52237126")})
    PopupViewController:addPopupView(view)
end
--跳转召唤界面
function NCPetConTractView:onClickBtnGoCall( ... )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    --二次确认
    local data = { desc = "52237123",btnCallBack = function ()
          self.ctrl:gotoConTractCallView()
    end}
    local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"FestivalActConfimView.ccbi")
    PopupViewController:call("addPopupView", view)
end
function NCPetConTractView:onClickBtnUnlock()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local info = self.ctrl.composeData[self.curSelectItemId]
    if not info then return end
    self.ui.m_btnUnlock:setEnabled(false)
    self.ctrl:reqUnlockItem(self.curSelectItemId,info.composeId)
end
function NCPetConTractView:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, "NCPetConTract_refresh")
    unregisterScriptObserver(self, "NCPetConTract_ui")
end
function NCPetConTractView:onEnter()
    self:setTitleName(getLang("52236983"))
    self:refreshUI()
    registerScriptObserver(self, self.createArcTB, "NCPetConTract_ui")
    registerScriptObserver(self, self.refreshUI, "NCPetConTract_refresh")
    
end


return NCPetConTractView
