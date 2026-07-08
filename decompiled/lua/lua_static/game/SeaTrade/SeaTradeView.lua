--码头航海贸易 界面
local SeaTradeView = class('SeaTradeView', PopupBaseView)

local SeaTradeCtl = require('game.SeaTrade.SeaTradeCtl'):getInstance()

function SeaTradeView:create()
    local view = SeaTradeView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "SeaTrade_face")
	Drequire("game.SeaTrade.SeaTradeView_ui"):create(view, 0)
	if view:initView() then return view end
end

function SeaTradeView:initView()
    SeaTradeCtl:reqData()
    self.ui.m_lblSpeedTimes1:setString(getLang('52226940', ''))-- 52226940=加速次数：{0}
    local ani = utils.createSpine( 'SeaTradeBg' )
    if  ani then
        self.ui.m_nodeAni:addChild( ani)
        ani:setAnimation(0, "animation", true)
    end
    return true
end

function SeaTradeView:refreshUI()
    local data = SeaTradeCtl:getData()
    self.ui.m_lblSpeedTimes:setString(data.speedTimes.."/"..data.speedLimit)
    local offest = self.ui.m_listTableView:getContentOffset()
    self.ui:setTableViewDataSource("m_listTableView",data.ships)
    if offest.y <= 0 then
        self.ui.m_listTableView:setContentOffset(cc.p(offest.x, offest.y))
    end
    local unlockNum = SeaTradeCtl:getUnlockNum()
    self.ui.m_btnOneSend:setVisible(unlockNum > 1)
    self.ui.m_btnOneReward:setVisible(unlockNum > 1)
    self.ui.m_btnOneSend:setEnabled(true)
    self.ui.m_btnOneReward:setEnabled(true)
end
function SeaTradeView:getSendNum()
    local data = SeaTradeCtl:getData()
    local sendNum = 0
    for i,v in ipairs(data.ships) do
        local state = tonumber( v.state)
        if state == SeaTradeCtl.SHIPSTATE.FREE and not string.isNilOrEmpty(v.itemId)then
           sendNum = sendNum + 1
        end
    end
    return sendNum
end
function SeaTradeView:getRewardNum()
    local data = SeaTradeCtl:getData()
    local rewardNum = 0
    for i,v in ipairs(data.ships) do
        local state = tonumber( v.state)
        if state == SeaTradeCtl.SHIPSTATE.REWARD  then
            rewardNum = rewardNum + 1
        end
    end
    return rewardNum
end
function SeaTradeView:onClickSend()
    if self:getSendNum()  > 0 then
        self.ui.m_btnOneSend:setEnabled(false)
        SeaTradeCtl:reqOneKeySend()
    else
        --52247735=没有可派遣船只
        LuaController:flyHint("", "", getLang("52247735"))
    end
  
end
function SeaTradeView:onClickReward()
    if self:getRewardNum() > 0 then
        self.ui.m_btnOneReward:setEnabled(false)
        SeaTradeCtl:reqOneKeyReward()
    else
        --52247736=没有可领取的奖励
        LuaController:flyHint("", "", getLang("52247736"))
    end 
end
function SeaTradeView:onEnter()
    self:setTitleName(getLang("52247731"))
    SeaTradeCtl:getEvent('MSG_SEATRADE_REFRESH'):add(self.refreshUI,self)
end

function SeaTradeView:onExit()
    SeaTradeCtl:getEvent('MSG_SEATRADE_REFRESH'):remove(self.refreshUI,self)
end

return SeaTradeView