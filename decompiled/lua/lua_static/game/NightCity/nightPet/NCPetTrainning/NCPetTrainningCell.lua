--宠物训练cell
local PROGRESS_WIDTH= 310
local NCPetTranningCtl = require("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningCtl")
local NCPetTrainningCell = class("NCPetTrainningCell", function()
    return CCTableViewCell:new() 
end)

function NCPetTrainningCell:create()
    local view = NCPetTrainningCell.new()
    Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningCell_ui"):create(view, 0)
    view:initCell()
    return view
end
function NCPetTrainningCell:initCell( ... )
    tolua.cast(self.ui.m_progress, "cc.ClippingRectangleNode")
    self.ctrl = NCPetTranningCtl.getInstance()
end
function NCPetTrainningCell:refreshCell( info, idx )
    self.index = idx + 1
    self.info = info
    self.ui.m_nodeTrain:setVisible(info.state == PET_SOLT_STATE.TRAINING)
    self.ui.m_nodeLock:setVisible(info.state == PET_SOLT_STATE.LOCK)
    self.ui.m_nodeIdle:setVisible(info.state == PET_SOLT_STATE.FREE)
    
    local icon = "xunlian_"
    local sf = CCLoadSprite:call("getSF",  icon..info.slotId..".png")
    if sf then
        self.ui.m_sprNum:setSpriteFrame(sf)
    end
    CCCommonUtilsForLua:call("setSpriteGray",  self.ui.m_sprNum, false)
    if info.state == PET_SOLT_STATE.LOCK then
        self:refreshLOCKState(info)
    elseif info.state == PET_SOLT_STATE.TRAINING then
        self:refreshTRAININGState(info)
    end
end
function NCPetTrainningCell:getConditionFinish(info)
    local unlockParam = info.unlockParam
    local textFomat1 = "<s 18><c 9aa7c4ff>"
    local textFomat2 = "<c ff0000ff>"
    local textFomat3 = "<c 00ff00ff>"
    local text = ""
    local textFomat = ""
    if info.unlockCondition == "1" or info.unlockCondition == "0" then
        --永夜堡等级
        local buildInfo = NCFunBuildController:getInstance():getBuildInfoByBuildingkey(FUN_NC_BUILD_MAIN_ID)
        local level = buildInfo:getProperty('level')
        textFomat = level >= tonumber(unlockParam[1]) and textFomat3 or textFomat2
        text = textFomat1..getLang(info.unlockDialog,textFomat..unlockParam[1]..textFomat1)
        return level >= tonumber(unlockParam[1]),text
    elseif info.unlockCondition == "2"  then
        local index = 0
        local ownPetData = self.ctrl.petModel:getPetData()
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
function NCPetTrainningCell:refreshLOCKState(info)
      --是否满足解锁条件
      
      local buildInfo = NCFunBuildController:getInstance():getBuildInfoByBuildingkey(FUN_NC_BUILD_MAIN_ID)
      local level = buildInfo:getProperty('level')
      local isConditionFinish ,text = self:getConditionFinish(info)
       self.ui.m_unlockClick:setVisible(isConditionFinish)
      
       self.ui.m_btnUnlock:setEnabled(true)
       local tempLb = cc.Label:createWithSystemFont(getLang(info.unlockDialog,unpack(info.unlockParam)), "Helvetica", 18)
       local width = tempLb:getContentSize().width
       width = width > 305 and 305 or width
       local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
       self.ui.m_nodeLockDesc:removeAllChildren()
       self.ui.m_nodeLockDesc:addChild(contentLabel)
       --数字zhihui
       CCCommonUtilsForLua:call("setSpriteGray",  self.ui.m_sprNum, true)
      
end
function NCPetTrainningCell:refreshTRAININGState(info)
    if not self.m_petItem then
        self.m_petItem = Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetItem"):create()
        self.ui.m_nodeItem:addChild(self.m_petItem)
    end
    local petInfo = self.ctrl.petModel:getPetObjById(info.petId )
    self.m_petItem:refreshCell(petInfo)
   
    local btnTitle = ""
    --倒计时
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry =nil
    end
    local isCountDown = info.startTime + info.time > getTimeStamp()
    self.ui.m_nodeLbTrain:setVisible(isCountDown)
    self.ui.m_nodeLbFinish:setVisible(not isCountDown)
    self.ui.m_lbExp:setString("+"..info.exp)
    self.ui.m_btnGet:setEnabled(true)
    self.ui.m_nodeBtnEffect:removeAllChildren()
    if  isCountDown then
        --倒计时
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateTime(dt)
        end, 1, false))
       
        self:updateTime(0)
        
        btnTitle = getLang("52237031")
    else
       --训练完成
        btnTitle = getLang("133109")
        self.ui.m_lbTime:setString(getLang("103673"))
        self:createParticle(self.ui.m_nodeBtnEffect)
        self.ui.m_lb3:setString("Exp")
        local rect = self.ui.m_progress:getClippingRegion()
        rect.width =  PROGRESS_WIDTH
        self.ui.m_progress:setClippingRegion(rect)
        self.ui.m_proLiuguang:setVisible(false)
    end
    
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet,btnTitle)
    self.ui.m_lbCurLV:setString("Lv."..petInfo.level)
    self.ui.m_lbNextLV:setString("Lv."..petInfo.level + 1)
end
function NCPetTrainningCell:createParticle(parentNode, blingScale)
	for j=0,2 do
        local particle = ParticleController:call("createParticle", "DragonCristal_4_"..tostring(j))
        particle:setScale(blingScale or 1)
        local size = parentNode:getContentSize()
        particle:setContentSize(size)
        parentNode:addChild(particle, -1)
    end
end

function NCPetTrainningCell:updateTime(dt)
     local leftTime = self.info.startTime +  self.info.time - getTimeStamp()
     if leftTime >= 0 then 
        self.ui.m_lbTime:setString(format_time(leftTime))
        local rect = self.ui.m_progress:getClippingRegion()
        rect.width = (getTimeStamp() - self.info.startTime )/self.info.time * PROGRESS_WIDTH
        self.ui.m_progress:setClippingRegion(rect)
        self.ui.m_proLiuguang:setVisible(rect.width  > 5 and rect.width <= 300)
        local x,y = self.ui.m_progress:getPosition()
        self.ui.m_proLiuguang:setPosition(ccp( x + rect.width,10))
     
     else
        --训练完成 可领奖
        self:refreshTRAININGState(self.info)
     end
end

function  NCPetTrainningCell:onEnter()
    registerScriptObserver(self, self.playFinish, "NCPetTranning_Finish")
end
function NCPetTrainningCell:onExit()
    unregisterScriptObserver(self, "NCPetTranning_Finish")
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function NCPetTrainningCell:onClickBtnGet()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.info.state == PET_SOLT_STATE.TRAINING then
        --槽位训练中
       
        if self.info.startTime +  self.info.time <= getTimeStamp() then
            --训练完成
            self.ui.m_btnGet:setEnabled(false)
            self.ctrl:reqFinish(self.info.slotId)
        else
            --终止训练
            local data = { desc = "52237142",btnCallBack = function ()
                  self.ui.m_btnGet:setEnabled(false)
                  self.ctrl:reqStopTranning(self.info.slotId)
            end}
            local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"FestivalActConfimView.ccbi")
            PopupViewController:call("addPopupView", view)
        end
    end
end
function NCPetTrainningCell:onClickBtnSelect()
      SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
      --槽位空闲中
      local ownedPetList = self.ctrl:getCanTrainningPet()
      if #ownedPetList < 1 then
        --没有宠物
        LuaController:flyHint("", "", getLang("52237297")) 
        return
      end
      local view = Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetView"):create(self.info.slotId)
      if view then
          PopupViewController:addPopupInView(view)
      end
end



 function NCPetTrainningCell:onClickBtnUnlock()
      SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
      self.ui.m_btnUnlock:setEnabled(false)
      self.ctrl:reqUnlockSlot(self.info.slotId)
 end
return NCPetTrainningCell                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                
