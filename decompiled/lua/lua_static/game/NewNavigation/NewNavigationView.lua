--码头航海贸易 界面
local NewNavigationView = class('NewNavigationView', PopupBaseView)

local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
local LuaAdController = require("game.controller.LuaAdController").getInstance()
   
function NewNavigationView:create(type)
    local view = NewNavigationView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "SeaTrade_face")
	Drequire("game.NewNavigation.NewNavigationView_ui"):create(view, 0)
	if view:initView(type) then return view end
end

function NewNavigationView:initView(type)
    NewNavigationCtl:reqData()
   -- self.ui.m_lblSpeedTimes1:setString(getLang('52226940', ''))-- 52226940=加速次数：{0}

    local ani_name = (type == 1) and  'SeaTradeBg' or 'SeaTradeBg_night'
    local ani = utils.createSpine(ani_name)
    if  ani then
        self.ui.m_nodeAni:addChild( ani)
        ani:setAnimation(0, "animation", true)
    end
     
    if  type == 2 then
        local y = self.ui.m_nodeAni:getPositionY()
        self.ui.m_nodeAni:setPositionY(y  -  20)
    end
     self.ui.m_pNodebg_2:setVisible(type == 2)
     self.ui.m_pNodebg_1:setVisible(type == 1)
     LuaAdController:getData({AD_TYPE.CARGO_BOX})
    return true
end

function NewNavigationView:refreshUI()
    local data = NewNavigationCtl:getData()
 --   self.ui.m_lblSpeedTimes:setString(data.speedTimes.."/"..data.speedLimit)
    local offest = self.ui.m_listTableView:getContentOffset()
    self.ui:setTableViewDataSource("m_listTableView",data.ships)
    if offest.y <= 0 then
        self.ui.m_listTableView:setContentOffset(cc.p(offest.x, offest.y))
    end
    local unlockNum = NewNavigationCtl:getUnlockNum()
    self.ui.m_btnOneSend:setVisible(unlockNum > 1)
    self.ui.m_btnOneReward:setVisible(unlockNum > 1)
    self.ui.m_btnOneSend:setEnabled(true)
    self.ui.m_btnOneReward:setEnabled(true)
end
function NewNavigationView:getSendNum()
    local data = NewNavigationCtl:getData()
    local sendNum = 0
    for i,v in ipairs(data.ships) do
        local state = tonumber( v.state)
        if state == NewNavigationCtl.SHIPSTATE.FREE and not string.isNilOrEmpty(v.itemId)then
           sendNum = sendNum + 1
        end
    end
    return sendNum
end
function NewNavigationView:getRewardNum()
    local data = NewNavigationCtl:getData()
    local rewardNum = 0
    for i,v in ipairs(data.ships) do
        local state = tonumber( v.state)
        if state == NewNavigationCtl.SHIPSTATE.REWARD  then
            rewardNum = rewardNum + 1
        end
    end
    return rewardNum
end
function NewNavigationView:onClickSend()
    if self:getSendNum()  > 0 then
        self.ui.m_btnOneSend:setEnabled(false)
        NewNavigationCtl:reqOneKeySend()
    else
        --52247735=没有可派遣船只
        LuaController:flyHint("", "", getLang("52247735"))
    end
  
end
function NewNavigationView:onClickReward()
    

     local   isAdvReward =PortActController:call("isCanRwd")

    gNotifierCenter:trigger("NewNavigation_onClickReward")
   
    if self:getRewardNum() > 0 then
        self.ui.m_btnOneReward:setEnabled(false)
        NewNavigationCtl:reqOneKeyReward()
    else

        if  isAdvReward then
            return
        end 
        --52247736=没有可领取的奖励
        LuaController:flyHint("", "", getLang("52247736"))
    end 
end

function NewNavigationView:playAdv()
    PopupViewController:call("removePopupView", self)
    AllianceManager:call("getInstance"):call("showRecAlliance")
    LuaAdController:playVideo(AD_TYPE.CARGO_BOX)
end 
function NewNavigationView:onEnter()
    self:setTitleName(getLang("52247731"))
    NewNavigationCtl:getEvent('MSG_SEATRADE_REFRESH'):add(self.refreshUI,self)
     gNotifierCenter:listen("NewNavigation_PlayAdv", self.playAdv, self)
    
end

function NewNavigationView:onExit()
    NewNavigationCtl:getEvent('MSG_SEATRADE_REFRESH'):remove(self.refreshUI,self)
    gNotifierCenter:ignore("NewNavigation_PlayAdv", self.playAdv, self)
end

return NewNavigationView