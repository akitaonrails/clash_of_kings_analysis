--[[
    BargainKingHistoryCell
    砍价记录-Cell
]]

local BargainKingHistoryCell = class("BargainKingHistoryCell", cc.Layer)

function BargainKingHistoryCell:create()
    local view = BargainKingHistoryCell.new()
    Drequire("game.FestivalActivities.BargainKing.BargainKingHistoryCell_ui"):create(view)
    if view:initView() then
        return view
    end
    return false
end

function BargainKingHistoryCell:initView()

    return true
end


function BargainKingHistoryCell:refreshCell(cellInfo, idx)
    self.m_cellData = cellInfo
    --[[
        我的摊位的砍价记录
        -- type = "history" or "log"
        name            String  砍价人姓名
        bargain         int     砍价，砍掉多少钻石
        bargainTime     long    砍价时间
        isBargainKing   boolean 是否是砍价王 true false
    ]]

    local dialog = ""
    if self.m_cellData.type == "history" then
        --[[
            52045234=领主{0}帮你砍掉{1}<p diamond.png>
            52045235=领主{0}帮你砍掉{1}<p diamond.png>——砍价王
        ]]
        dialog = self.m_cellData.isBargainKing == "1" and "52045235" or "52045234"
    elseif self.m_cellData.type == "log" then
        --[[
            52045249=帮助{0}砍掉{1}<p diamond.png>
            52045250=帮助{0}砍掉{1}<p diamond.png>（砍价王）
        ]]
        dialog = self.m_cellData.isBargainKing == "1" and "52045250" or "52045249"
    end

    self.ui.m_historyLabel:setString(getLang(dialog, self.m_cellData.name, self.m_cellData.bargain))

    local left = GlobalData:call("getTimeStamp") - self.m_cellData.bargainTime/1000
    if left < 60 then
        self.ui.m_timeLabel:setString(getLang("112136")) -- 刚刚
    elseif left < 3600 then
       local minite = math.floor(left / 60)
        self.ui.m_timeLabel:setString(minite..getLang("112137")) --几分钟前
    elseif left < 86400 then
        local hour = math.floor(left / 3600)
        self.ui.m_timeLabel:setString(getLang("3200099", hour))  --3200099={0}小时前
    else
        local day = math.floor(left / 86400)
        self.ui.m_timeLabel:setString(getLang("3200097", day))  --3200097={0}天前
    end
end

return BargainKingHistoryCell
