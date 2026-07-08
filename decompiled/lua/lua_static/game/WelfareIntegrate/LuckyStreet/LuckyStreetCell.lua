-- @Author:fenghaibin 
-- @Date: 2021-07-01
-- @Description: 好运街cell

local LuckyStreetCell = class("LuckyStreetCell", cc.TableViewCell)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()

function LuckyStreetCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyStreetCell.ccbi",0,nil,true,{'onClickLibao'})
    -- 6000028=未解锁
    self.ui.m_lockTxt:setString(getLang('6000028'))
end

function LuckyStreetCell:refreshCell( info, idx )
    local is_lock = table.isNilOrEmpty(info)
    self.ui.m_shopNode:setVisible( not is_lock )
    self.ui.m_lockNode:setVisible( is_lock )
    if table.isNilOrEmpty(info) then
        return
    end
    self.m_info = info
end

function LuckyStreetCell:onClickLibao( pSender )
    if utils.delayClickBtn(pSender, 1) then
        return
    end
    if self.m_info.userBuyLimit == self.m_info.userBuyNum then
        LuaController:flyHint("","",getLang("9440329"))  --9440329=已购买完毕
        return 
    end
    if self.m_hasSetDisable then
        LuaController:flyHint("","",getLang("690199"))
        return 
    end
    local view = Drequire("game.WelfareIntegrate.LuckyStreet.LuckyStreetLibaoView"):create(self.m_info)
    PopupViewController:addPopupView(view)
end

function LuckyStreetCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function LuckyStreetCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function LuckyStreetCell:update()
    if table.isNilOrEmpty(self.m_info) then
        return
    end
    local curTime = getTimeStamp()
    local endTime = atoi(self.m_info.giftEndTime) / 1000
    local timeTxt = getLang('690199')
    if curTime < endTime then
        timeTxt = getLang('690193', format_time(endTime - curTime))
    elseif not self.m_hasSetDisable then
        self.m_hasSetDisable = true
    end
    self.ui.m_pLabelProcess:setString(timeTxt)
    self.ui.m_pLabelDes:setString(getLang('690194'))
end

return LuckyStreetCell