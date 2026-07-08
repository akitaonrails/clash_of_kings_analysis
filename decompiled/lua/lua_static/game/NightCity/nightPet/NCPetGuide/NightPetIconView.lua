--宠物引导领奖界面
local NightPetIconView = class('NightPetIconView', PopupBaseView)
local NCPetGuideCtl = require('game.NightCity.nightPet.NCPetGuide.NCPetGuideCtl').getInstance()

function NightPetIconView:create()
    local view = NightPetIconView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NightPetIconView.ccbi",1,nil,true,
        {'onClickClose', 'onClickGet'})
    if view:initView() then
        return view
    end
end

function NightPetIconView:initView()
    self:registerTouchFuncs()
   
    self:refreshView()
    return true
end

function NightPetIconView:refreshView()
    -- 刷新界面
    
   -- self.ui.m_lblTitle:setString(getLang("52227017"))
    self.ui.m_lblContent:setString(getLang("52237022"))
    self.ui.m_lbTask:setString(getLang("52237023"))
    self.ui.m_btnGet:setEnabled(not NCPetGuideCtl.isGetIconReward)
    self.isFinish = NCPetGuideCtl:isFinishLevel()
    local btnTitle = ""
    if not self.isFinish then
        btnTitle = "138113"
    elseif  NCPetGuideCtl.isGetIconReward == false then
        btnTitle = "52226945"
    end
   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang(btnTitle)) --138113=前往
  
end
function NightPetIconView:onClickGet()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 领奖
    if not self.isFinish then
        CCCommonUtilsForLua.jumpToTarget("13", FUN_NC_BUILD_MAIN_ID)
    elseif NCPetGuideCtl.isGetIconReward == false then
        local function callBack()
            self:call('closeSelf')
            NCPetGuideCtl:setGuideEnd()
        end
        NCPetGuideCtl:reqGuideIconReward(callBack)
    end
end

function NightPetIconView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function NightPetIconView:onTouchMoved(x, y)

end

function NightPetIconView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        self:onClickClose()
    end
end

function NightPetIconView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NightPetIconView:onEnter()
    
end
function NightPetIconView:getGuideNode(key)
    if key == "LUA_btn_NightPetIcon_reward"  then
        
        return self.ui.m_btnGet
    end
end

function NightPetIconView:onExit()
    
end

return NightPetIconView
