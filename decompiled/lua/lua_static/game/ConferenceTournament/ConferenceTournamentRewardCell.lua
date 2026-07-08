
local ConferenceTournamentRewardCell = class("ConferenceTournamentRewardCell", cc.TableViewCell)

function ConferenceTournamentRewardCell:create()
    local cell = ConferenceTournamentRewardCell.new()
    Drequire("game.ConferenceTournament.ConferenceTournamentRewardCell_ui"):create(cell, 0)
    return cell
end

function ConferenceTournamentRewardCell:refreshCell(info, idx)
    self.info = info
    self.idx = idx

    if self.info.title1 then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_arrowSp:setVisible(false)
        self.ui.m_bg1:setVisible(false)
        self.ui.m_bg2:setVisible(true)
        self.ui.m_titleLabel1:setVisible(true)
        self.ui.m_titleLabel2:setVisible(false)
        self.ui.m_titleLabel1:setString(self.info.title1)
    elseif self.info.title2 then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_arrowSp:setVisible(true)
        self.ui.m_bg1:setVisible(true)
        self.ui.m_bg2:setVisible(false)
        self.ui.m_titleLabel1:setVisible(false)
        self.ui.m_titleLabel2:setVisible(true)
        self.ui.m_titleLabel2:setString(self.info.title2)

        if self.info.offset then
            self.ui.m_titleLabel2:setPositionX(68)
            self.ui.m_bg1:setVisible(false)
            self.ui.m_bg2:setVisible(true)
        else
            self.ui.m_titleLabel2:setPositionX(18)
        end

        if self.info.fontSize then
            self.ui.m_titleLabel2:setSystemFontSize(self.info.fontSize)
        end

        if self.info.open then
            self.ui.m_arrowSp:setRotation(90)
        else
            self.ui.m_arrowSp:setRotation(0)
        end
    else
        self.ui.m_titleNode:setVisible(false)
        self.ui.m_rewardNode:setVisible(true)
		if info.start_rank == info.end_rank then
			self.ui.m_text1:setString(getLang("105828", info.start_rank))
		else
			self.ui.m_text1:setString(getLang("105828", info.start_rank .. "-" .. info.end_rank))
		end
		
		XEvtTimer:getRewardById(info.formal_reward_id, function(rwdData)
			self.ui:setTableViewDataSource("m_contentTable", rwdData)
		end)
    end
end

return ConferenceTournamentRewardCell
