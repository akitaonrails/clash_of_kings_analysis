-------------------------------------------- ActivityRankListRankCell Start --------------------------------------------
local ActivityRankListRankCell = class("ActivityRankListRankCell", function()
    return cc.Layer:create()
end)
-- local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function ActivityRankListRankCell:create(idx)
    local ret = ActivityRankListRankCell.new()
    Drequire("game.rank.ActivityRankListRankCell_ui"):create(ret)

    return ret
end

function ActivityRankListRankCell:refreshCell(info , idx)
    self.m_info = info

    self.ui.m_sprBG1:setVisible(false)
    self.ui.m_sprBG2:setVisible(false)
    self.ui.m_sprBG3:setVisible(false)
    self.ui.m_sprBG4:setVisible(false)

    local m_index = info.rankNum
    if m_index == 1 then
        self.ui.m_numspr1:setVisible(true)
        self.ui.m_numspr2:setVisible(false)
        self.ui.m_numspr3:setVisible(false)
        self.ui.m_sprBG1:setVisible(true)
    elseif m_index == 2 then
        self.ui.m_numspr1:setVisible(false)
        self.ui.m_numspr2:setVisible(true)
        self.ui.m_numspr3:setVisible(false)
        self.ui.m_sprBG2:setVisible(true)
    elseif m_index == 3 then
        self.ui.m_numspr1:setVisible(false)
        self.ui.m_numspr2:setVisible(false)
        self.ui.m_numspr3:setVisible(true)
        self.ui.m_sprBG3:setVisible(true)
    else
        self.ui.m_numspr2:setVisible(false)
        self.ui.m_numspr1:setVisible(false) 
        self.ui.m_numspr3:setVisible(false)        
    end
    if info.myId == tostring(info.rankInfo.uid) then -- 是自己
        self.ui.m_sprBG4:setVisible(true)
        if info.myHide == "1" then
            self.ui.m_text1:setString(getLang("140473"))
            self.ui.m_text2:setString("")
        else
            self.ui.m_text1:setString(info.rankInfo.name)
            self.ui.m_text2:setString(getLang("111895",info.rankInfo.name))
        end
    else
        local isHideName = info.hideKing == "1"
        if isHideName then
            self.ui.m_text1:setString(getLang("140473"))
            self.ui.m_text2:setString("")
        else
            self.ui.m_text1:setString(info.rankInfo.name)
            self.ui.m_text2:setString(getLang("111895",info.rankInfo.sid))
        end
    end
    
    self.ui.m_text3:setString(info.rankInfo.val)
end

function ActivityRankListRankCell:onEnter()
end

function ActivityRankListRankCell:onExit()
end

function ActivityRankListRankCell:onTouchBegan(x, y)
    return false
end

function ActivityRankListRankCell:onTouchMoved(x, y)
end

function ActivityRankListRankCell:onTouchEnded(x, y)
end



-------------------------------------------- ActivityRankListRankCell End --------------------------------------------

return ActivityRankListRankCell