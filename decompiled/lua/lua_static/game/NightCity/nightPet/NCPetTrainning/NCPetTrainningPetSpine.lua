--宠物训练 宠物spine cell

local NCPetTrainningPetSpine = class("NCPetTrainningPetSpine", cc.Node)
local QIPAO_TYPE={
    TRANNING_FINISH = 1,
    PET_TEXT = 2,
    REWARD = 3, 
}
function NCPetTrainningPetSpine:create()
    local view = NCPetTrainningPetSpine.new()
   -- Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetSpine_ui"):create(view, 0)
  
   utils.getExtendClass( "Template_ui" ):create(view,"NCPetTrainningPetSpine.ccbi",0,nil,true, {"onClickSpine"})
    view:initCell()
    return view
end

function NCPetTrainningPetSpine:initCell()
    self.ctrl = require("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningCtl").getInstance()
   
    self.rewardId = ""
    self:setAnchorPoint(0.5,0)
    self.curType = 0
end

function NCPetTrainningPetSpine:refreshCell( info, idx )
     --spine 展示
    self.info = info
    if info == nil then return end

    self.info.nextTextTime = 0
    local petId = info.petId
    local petInfo = self.ctrl.petModel:getPetObjById(petId)
   
    local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
    local aniNode = NCPetBaseInfo:getPetAnimation(petInfo.baseConfig)
    self.ui.m_nodeSpine:removeAllChildren()
    self.ui.m_nodeSpine:addChild(aniNode)
    --刷新奖励类气泡
    self:refreshQipaoReward()
    -- --刷新训练完成气泡
    self:refreshQipaoFinish()
 
end
function NCPetTrainningPetSpine:refreshQipaoFinish()
    local trainLeftTime = self.info.startTime + self.info.time - getTimeStamp()
    if trainLeftTime <= 0 then
        self:randomQipao(QIPAO_TYPE.TRANNING_FINISH)
    else
        runTimeDelayFunc(self,function () 
            self:randomQipao(QIPAO_TYPE.TRANNING_FINISH)
        end,trainLeftTime)
    end
end
function NCPetTrainningPetSpine:refreshQipaoReward()
    --奖励类气泡开启倒计时
    local qipaoConfig =  self.ctrl.qipaoConfig[2]
    local slotId = tonumber(self.info.slotId) 
    local slotData =  self.info
    local trainTime = slotData.time
    local startT = trainTime * qipaoConfig.startRatio + slotData.startTime
    local endT = trainTime * qipaoConfig.endRatio + slotData.startTime
    local now = getTimeStamp()
    if not slotData.isQipaoReward and  now < endT then
        --奖励类气泡没领奖
        startT = now >startT and now or startT
        self.randomTime =  math.random(startT,endT )
        local leftTime =   self.randomTime - now
        runTimeDelayFunc(self,function () 
            self:randomQipao(QIPAO_TYPE.REWARD)
        end,leftTime)	
    end 
end
function  NCPetTrainningPetSpine:randomQipao(type)
    if type <= self.curType then
        return
    end
    self.curType = type
    --随机气泡
    self.ui.m_nodeQipao:setVisible(true)
   if type == QIPAO_TYPE.REWARD then
        --奖励类型
        self.rewardId = self.ctrl:getRandomQipaoRewardId().rewardId
        self.ui.m_lbText:setString(getLang("52237043"))
    elseif  type == QIPAO_TYPE.PET_TEXT or type == QIPAO_TYPE.TRANNING_FINISH then
        --文字类型
        local text = ""
        if type == QIPAO_TYPE.PET_TEXT then
            --放入宠物
            local petInfo = self.ctrl.petModel:getPetObjById(self.info.petId)
            local petDialog = string.split(petInfo.baseConfig.dialog,",") or {"52236992"}
            local descIndex=  math.random(1,#petDialog)
            local descId = petDialog[descIndex]
            text = getLang(descId)
            self.info.nextTextTime = getTimeStamp() + self.ctrl.qipaoConfig[1]
        elseif type == QIPAO_TYPE.TRANNING_FINISH then
              --训练完成
              text = getLang("103673")
        end
       
        self.ui.m_lbText:setString(text)
        local delayTime = cc.DelayTime:create(2)
        local callFunc = cc.CallFunc:create(function()
            self.curType = 0
            self.ui.m_nodeQipao:setVisible(false)
        end)
        self.ui.m_nodeQipao:stopAllActions()
        self.ui.m_nodeQipao:runAction(cc.Sequence:create(delayTime,callFunc))
       
    end
   
    local size = self.ui.m_lbText:getContentSize()
    local width = size.width
    if width > 100 then
        self.ui.m_lbText:setDimensions(100,0)
        width = 100
    end
    self.ui.m_talkQiPaoSpr:setPreferredSize(cc.size(width+30, size.height +50))
end


function NCPetTrainningPetSpine:onClickSpine()
   SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
   if  self.rewardId ~= "" then
        --气泡奖励领奖
        self.ui.m_btnReward:setEnabled(false)
        self.ctrl:reqQipaoReward( self.info.slotId,self.rewardId,function(tbl)
            self.ui.m_nodeQipao:setVisible(false)
            self.rewardId = ""
            self.curType = 0
            self.ui.m_btnReward:setEnabled(true)
            if not table.isNilOrEmpty(tbl.rewards) then
                createTableFlyReward(tbl.rewards)
            end
            --气泡领奖后如果训练完成谈完成气泡
            self:refreshQipaoFinish()
        end)
    elseif  getTimeStamp() >=   self.info.nextTextTime  then
        --文字气泡
        self:randomQipao(QIPAO_TYPE.PET_TEXT)
    end
   

end
function NCPetTrainningPetSpine:onEnter()
   
end

function NCPetTrainningPetSpine:onExit()
  
  
end



return NCPetTrainningPetSpine
