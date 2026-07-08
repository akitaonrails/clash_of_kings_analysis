local DispatchCell = class("DispatchCell", cc.TableViewCell)

function DispatchCell:create()
    return DispatchCell.new()
end

function DispatchCell:ctor()
    Drequire("game.worldCraft.match.DispatchCell_ui"):create(self, 0)
    self.ui.m_presentBtn:setSwallowsTouches(false)
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function DispatchCell:refreshCell(info, idx)
    self.info = info
    self.ui.m_nameText:setString(getLang(info.pDialogId))

    if atoi(info.now) > 0 then
        self.ui.m_presentBtn:setEnabled(true)
    else
        self.ui.m_presentBtn:setEnabled(false)
    end

    if not self.ctrl.captain then
        self.ui.m_presentBtn:setEnabled(false)
    end

    local numStr = string.join("", getLang("110127"), info.now, "/", info.total)
    self.ui.m_numText:setString(numStr)

    self:addReward()
end

function DispatchCell:addReward()
    self.ui.m_iconContainer:removeAllChildren()

    local rewardItems = {}
    for _, rwd in ipairs(self.info.reward or {}) do
        if rwd.type == "7" then
            rwd.value.type = 0
            table.insert(rewardItems, rwd.value)
        elseif rwd.type == "14" then
            rwd.value.type = 1
            table.insert(rewardItems, rwd.value)
        end
    end

    local startX = 18
    for index, reward in ipairs(rewardItems) do 
        local node = getRewardItemNode(reward, 80)
        node:setPositionX(startX)
        self.ui.m_iconContainer:addChild(node)

        startX = startX + 120
    end
end

function DispatchCell:onClickPresent()
    local view = Drequire("game.worldCraft.match.DispatchMember").new(self.info)
    PopupViewController:addPopupInView(view)
end

return DispatchCell