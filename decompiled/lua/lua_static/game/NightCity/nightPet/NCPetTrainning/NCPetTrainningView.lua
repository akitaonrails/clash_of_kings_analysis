--宠物训练界面

local NCPetTrainningView = class("NCPetTrainningView", PopupBaseView)

function NCPetTrainningView:create()
    local view = NCPetTrainningView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "NightPet_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPetExt_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPetIcon_face")
    Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningView_ui"):create(view, 1)
    if view:initView() then return view end
end

function NCPetTrainningView:ctor()
    self.ctrl = require("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningCtl").getInstance()
  
end

function NCPetTrainningView:initView()
    self.ctrl:reqData()
    --self:test()
    return true
end
function NCPetTrainningView:test()
    self.ctrl.spineData = {}
    for i,v in ipairs(self.ctrl.slotData) do
        v.state = PET_SOLT_STATE.TRAINING
        v.startTime = getTimeStamp()
        v.petId ="52260936"
        v.isQipaoReward = false
        v.time = 10
        table.insert(self.ctrl.spineData, {slotId = v.config.slotId,petId = v.petId})
    end
end

function NCPetTrainningView:refreshUI(ref)
    --槽位
   self:refreshDownSlot()
   if ref and ref:getValue() then
      -- 更新某一个槽位
      local slotId = ref:getValue() 
      self:refreshUPSlotById(slotId)
      return
   end
   for i,v in ipairs(self.ctrl.slotData) do
       self:refreshUPSlotById(v.slotId)

   end
end
function NCPetTrainningView:refreshDownSlot()
    self.ui:setTableViewDataSource("m_tbSlot", self.ctrl.slotData)
end
function NCPetTrainningView:refreshUPSlotById(slotId)
    local slotData = self.ctrl.slotData[slotId]
    if not slotData then
        return
    end
    self.ui["m_lbSlotNum"..slotId]:setString(slotId)
    self.ui["m_sprLock"..slotId]:setVisible(slotData.state == PET_SOLT_STATE.LOCK)
    self.ui["m_nodeSolt"..slotId]:removeAllChildren()
    if slotData.state == PET_SOLT_STATE.TRAINING then
        --创建spine
        local spine = Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetSpine"):create()
        self.ui["m_nodeSolt"..slotId]:addChild(spine)
        spine:refreshCell(slotData)
    end
end

function NCPetTrainningView:onClickSlot(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local tag = pSender:getTag()
    if tag < 1 or  tag > 3 then return end
    local slotData = self.ctrl.slotData[tag]
    if not  slotData then return end
    local function getTranningNum()
        local num = 0
        for i,v in ipairs(self.ctrl.slotData) do
            if v.state == PET_SOLT_STATE.TRAINING then
                num = num + 1
            end
        end
        return num
    end
    if slotData.state == PET_SOLT_STATE.FREE and getTranningNum() == 0 then
        LuaController:flyHint("", "", getLang("52237390")) 
    end
end
function NCPetTrainningView:onClickHelp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang("52237035"),{title = getLang("52237033")})
    PopupViewController:addPopupView(view)
end
function NCPetTrainningView:onEnter()
    self:setTitleName(getLang("380200"))
    registerScriptObserver(self, self.refreshUI, "NCPetTranning_refresh")
    self:refreshDownSlot()
    
end
function NCPetTrainningView:onExit()
   
    unregisterScriptObserver(self, "NCPetTranning_refresh")
end
function NCPetTrainningView:getGuideNode(key)
    if  key == "LUA_btn_NightPetTrainningAdd" then
        local cell = self.ui.m_tbSlot:cellAtIndex(0)
        if cell then
           return cell.ui.m_btn1
        end
    end
end

return NCPetTrainningView
