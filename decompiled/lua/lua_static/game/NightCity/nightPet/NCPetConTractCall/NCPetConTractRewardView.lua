--宠物训练 选择宠物界面
local NCPetConTractRewardView = class("NCPetConTractRewardView", PopupBaseView)

function NCPetConTractRewardView:create()
    local view = NCPetConTractRewardView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "HeroBP_face")
    Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractRewardView_ui"):create(view, 0)
    if view:initView() then return view end
end

function NCPetConTractRewardView:ctor()
   
    self.ctrl = require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl"):getInstance()
    self.curIdx = 1
    self.rewardTitle =  self.ctrl:getRewardTitleData()
   
end

function NCPetConTractRewardView:initView()
     self.ui.m_tbTitleBtn:registerScriptHandler(function(tab, cell) self:tableCellTitleTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
     self.ui.m_tbTitleBtn:setDelegate()
     self:refreshUI()
    return true
end

function NCPetConTractRewardView:refreshUI()
    --刷新标题
    local offest = self.ui.m_tbTitleBtn:getContentOffset()
    self.ui:setTableViewDataSource("m_tbTitleBtn",  self.rewardTitle)
    if offest.x <= 0 then
        self.ui.m_tbTitleBtn:setContentOffset(cc.p(offest.x,0))
     end
    
    --刷新奖励内容
    local itemId =  self.rewardTitle[self.curIdx].itemId
    local rewardData = self.ctrl.rewardPool[itemId].rewards
    self.ui:setTableViewDataSource("m_tbReward",  rewardData)
  
end

function NCPetConTractRewardView:tableCellTitleTouched( tab, cell )
    if not cell then return end
    local idx = cell:getIdx() + 1
    if idx == self.curIdx then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    local lastInfo =    self.rewardTitle[self.curIdx] 
    local curInfo =   self.rewardTitle[idx]
       
    lastInfo.isSelect = false
    curInfo.isSelect = true
    self.curIdx = idx
    --清除点击石头首次解锁标记
    self.ctrl:clearFirstUnlockForItemId(curInfo.itemId)
    --通知召唤界面刷新宝箱红点和红点
    self:refreshBoxRedPoint()
    self:refreshUI()
end

function NCPetConTractRewardView:refreshBoxRedPoint()
    CCSafeNotificationCenter:postNotification("NCPetConTractCall_refreshBoxRedPoint")
end

function NCPetConTractRewardView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end

return NCPetConTractRewardView
