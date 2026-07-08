local DuoBaoActivityPopupCell = class("DuoBaoActivityPopupCell",
    function()
        return cc.Layer:create()
    end
)
DuoBaoActivityPopupCell.__index = DuoBaoActivityPopupCell

local win_state_unknow = "0"
local win_state_yes = "1"
local win_state_no = "2"
local win_state_open_later = "3"
local winSitTbl = {
                ["0"]=getLang("176369"),
                ["1"]=getLang("176371"),
                ["2"]=getLang("176370"),
                ["3"]=getLang("176377")} --176377=1分钟内开奖

function DuoBaoActivityPopupCell:create()
    local ret = DuoBaoActivityPopupCell.new()
    Drequire("game.activity.DuoBaoActivity.DuoBaoActivityPopupCell_ui"):create(ret)
    return ret
end

--     "name"  = "上官隨風"
--     "pic"   = "g024"
--     "point" = "300"
--     "rate"  = "0.6"
--     "time"  = "1526904449599"
--     "turn"  = "1"
        -- lv
-- }
function DuoBaoActivityPopupCell:updatePastLottery()
    self.ui.m_headNode:removeAllChildren()
    local pic = self.info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    local head = CCLoadSprite:call("createSprite", pic)
    head:setScale(0.5)
    self.ui.m_redNode:setVisible(false)
    self.ui.m_greenNode:setVisible(false)
    self.ui.m_lvNode:setVisible(true)
    self.ui.m_headNode:addChild(head)
    self.ui.m_numLabel:setString(getLang("176354",self.info.turn))     --176354=第{0}期
    self.ui.m_timeLabel:setString(getDateTime(self.info.time,"%Y-%m-%d"))     
    self.ui.m_desLabel11:setString(getLang("176358")) --176358=获奖者：
    self.ui.m_desLabel12:setString(self.info.name)
    self.ui.m_desLabel21:setString(getLang("176355")) --176355=幸运值：
    self.ui.m_desLabel22:setString(self.info.point)
    self.ui.m_desLabel31:setString(getLang("176356")) --176356=中奖率：
    self.ui.m_desLabel32:setString((tonumber(self.info.rate)*100).."%")
    self.ui.m_lvLabel:setString("Lv."..self.info.lv)
end

--     "point" = "256"
--     "rate"  = "0.512"
--     "state" = "0"
--     "time"  = "0"
--     "turn"  = "3"
-- }
function DuoBaoActivityPopupCell:updateBuyRecord()
    -- dump(winSitTbl,"winSitTbl+++")
    self.ui.m_headNode:removeAllChildren()
    local pic = DuoBaoActivityController.myHeadPic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    self.ui.m_lvNode:setVisible(false)
    self.ui.m_redNode:setVisible(self.info.state == win_state_no)
    self.ui.m_greenNode:setVisible(self.info.state == win_state_yes)
    self.ui.m_timeLabel:setVisible(self.info.state == win_state_yes or self.info.state == win_state_no)
    local head = CCLoadSprite:call("createSprite", pic)
    head:setScale(0.5)
    self.ui.m_headNode:addChild(head)
    self.ui.m_numLabel:setString(getLang("176354",self.info.turn))     --176354=第{0}期
    self.ui.m_timeLabel:setString(getDateTime(self.info.time,"%Y-%m-%d"))     
    self.ui.m_desLabel11:setString(getLang("176355")) --176355=幸运值：
    self.ui.m_desLabel12:setString(self.info.point)
    self.ui.m_desLabel21:setString(getLang("176356")) --176356=中奖率：
    self.ui.m_desLabel22:setString((tonumber(self.info.rate)*100).."%")
    self.ui.m_desLabel31:setString(getLang("176357")) --176357=中奖情况：
    self:changeActivityShowState()
end

function DuoBaoActivityPopupCell:changeActivityShowState(  )
    local obj = ActivityController:call("getInstance"):call("getActObj", "57273")
    if obj then
        local stageObj = obj:call("getCurActivityStageAndLeftTime")
        local case_cond = stageObj.curStage
        self.ui.m_desLabel32:setString(winSitTbl[self.info.state])
        if self.info.state == "0" and case_cond ~= ActivityStage.ActivityStage_Running then
            self.ui.m_desLabel32:setString(getLang("105801"))
        end
    else
        -- dump("error,update no activity 57273+++")
    end
end

function DuoBaoActivityPopupCell:refreshCell(info , idx)
    -- dump(info,"DuoBaoActivityPopupCell:refreshCellm+++")
    if not info then 
        return
    end
    self.info = info
    if info.viewType == duo_bao_popup_view_type_past_lottery then 
        self:updatePastLottery()
    elseif info.viewType == duo_bao_popup_view_type_buy_records then
        self:updateBuyRecord()
    end
end


return DuoBaoActivityPopupCell