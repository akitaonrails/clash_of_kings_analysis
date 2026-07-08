-- @Author: yanwei
-- @Date: 2021-05-26 10:59:30
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-26 10:59:30
-- 贸易cell
local NCTradeCell = class('NCTradeCell', cc.TableViewCell)
local NCTradeController = require('game.NightCity.control.NCTradeController')

local TradeState = {
    Idle = '1', -- 空闲
    InTrade = '2', -- 贸易中
    Reward = '3', -- 可领奖
}

function NCTradeCell:create()
    local cell = NCTradeCell.new()
    CCBLoadFile('NCTradeCell', cell)
    cell:initCell()
    return cell
end

function NCTradeCell:initCell()
    registerNodeEventHandler(self)

    -- language
    self.m_lblDispatch:setString(getLang('115154'))
    self.m_lblSpeed:setString(getLang('151435'))
    self.m_lblBack:setString(getLang('550039'))
    self.m_lblReward:setString(getLang('164234'))
    self.m_lblSailing:setString(getLang('52226978'))-- 52226978航行中
end

function NCTradeCell:refreshCell(info, idx)
    -- 刷新
    self.m_info = info
    self:unscheduleTime()
    self.m_nodeUnlock:setVisible(false)
    self.m_nodeLock:setVisible(false)
    local lock = info.lock or false
    local shipIcon = 'night_trade_state1'
    if lock then
        self.m_nodeLock:setVisible(true)
        self.m_lblLockLevel:setString(getLang('52226946', info.level)) -- 52226946=永夜港口达到{0}等级后解锁
    else
        self.m_nodeUnlock:setVisible(true)
        self.m_nodeReward:setVisible(true)
        self.m_sprFinish:setVisible(false)
        local state = info.state
        shipIcon = 'night_trade_state'..state
        for k,v in pairs(TradeState) do
            local node = self['m_nodeState'..v]
            if node then
                node:setVisible(state == v)
            end
        end
        local itemId = info.itemId
        local count = info.count
        self:createItem(self.m_nodeIcon, itemId, count)
        if state == TradeState.Idle then
            self.m_nodeAdd:setVisible(string.isNilOrEmpty(itemId))
            self.m_nodeReward:setVisible(not string.isNilOrEmpty(itemId))
            if string.isNilOrEmpty(itemId) then
                -- 未选中
                self.m_lblSelect:setString(getLang('52226939'))-- 52226939=点击选择贸易物品
            else
                -- 选中
                local costTime =  tonumber(info.costTime) or 0
                self.m_lblSelect:setString(getLang('52226941',format_time(costTime)))--52226941=预计{0}后船只返回
            end
        elseif state == TradeState.InTrade then
            self:scheduleTime()
            self:playSailing()
        elseif state == TradeState.Reward then
            self.m_sprFinish:setVisible(true)
        end
    end
    self.m_sprShip:setSpriteFrame(CCLoadSprite:call("loadResource", shipIcon..'.png'))
    CCCommonUtilsForLua:call("setSpriteGray", self.m_sprShip, lock)
end

function NCTradeCell:createItem(node, itemId, count)
    node:removeAllChildren()
    if string.isNilOrEmpty(itemId) then
        return
    end
    local goods_icon = utils.makeGoodsIcon(itemId,count,RewardTypeConfig.R_GOODS,{"blankFrame.png",
        90,1,{cc.c3b(255, 255, 255),20} })
    node:addChild(goods_icon)
end

function NCTradeCell:playSailing()
    -- 航行重的动画
    self.m_lblSailing:stopAllActions()
    local ext = ''
    self.m_lblSailing:runAction(cc.RepeatForever:create(cc.Sequence:create(cc.DelayTime:create(0.5), cc.CallFunc:create(function ()
        ext = ext..'.'
        if string.len(ext) > 3 then
            ext = ''
        end
        self.m_lblSailing:setString(getLang('52226978')..ext)-- 52226978航行中
    end))))
end

function NCTradeCell:scheduleTime()
    self:unscheduleTime()
    self:updateTime()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
end

function NCTradeCell:unscheduleTime()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function NCTradeCell:updateTime(dt)
    local endTime = tonumber(self.m_info.endTime)/1000
    local leftTime = endTime - getTimeStamp()
    if leftTime >= -1 then
        leftTime = math.max(leftTime, 0)
        self.m_lblTime:setString(getLang('52226941', format_time(leftTime)))--52226941=预计{0}后船只返回
    else
        self:unscheduleTime()
        NCTradeController:getInstance():reqData()
    end
end

function NCTradeCell:onClickAdd()
    -- 选择奖励
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.dockCity.NCTradeSelReward'):create(self.m_info)
    PopupViewController:addPopupView(view)
end

function NCTradeCell:onClickDispatch()
    -- 派遣
    if string.isNilOrEmpty(self.m_info.itemId) then
        self:onClickAdd()
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    NCTradeController:getInstance():reqSendShip(self.m_info.uuid, self.m_info.itemId)
end

function NCTradeCell:onClickSpeed()
    -- 加速
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    NCTradeController:getInstance():checkSpeedInfo(self.m_info.uuid)
end

function NCTradeCell:onClickBack()
    -- 召回
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    --52226953=警告
    --52226954=召回船只将无法获得任何奖励。
    local params = {
        title = getLang('52226953'),
        content = getLang("52226954"),
        btns = {
            {
                callback = function ()
                    NCTradeController:getInstance():reqRecallShip(self.m_info.uuid)
                end
            },
            {}
        }
    }
    local view = Drequire('game.NightCity.dockCity.NCTradeDialog'):create(params)
    PopupViewController:addPopupView(view)
end

function NCTradeCell:onClickReward()
    -- 领奖
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    NCTradeController:getInstance():reqShipReward(self.m_info.uuid)
end

function NCTradeCell:onEnter()
    
end

function NCTradeCell:onExit()
    self:unscheduleTime()
end

return NCTradeCell