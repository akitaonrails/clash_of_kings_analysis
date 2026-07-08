local Utils = Drequire('game.formationTrain.utils.Utils')
local MailExtraManager = require('game.Mail.extra.MailExtraManager')

local NewMailExtraArmysNode = class("NewMailExtraArmysNode", function() return cc.Layer:create() end )

function NewMailExtraArmysNode:create(mailInfo, isAtk, parentView)
    local view = NewMailExtraArmysNode.new()
    if view:initView(mailInfo, isAtk, parentView) then
        return view
    end
end

function NewMailExtraArmysNode:initView(mailInfo, isAtk, parentView)
    self.m_mailInfo = mailInfo
    self.m_isAtk = isAtk
    self.m_uid = mailInfo:getProperty('uid')
    self.control = MailExtraManager:getInstance()
    self.m_datas = {{},{}}
    self.m_listData = {}
    self.m_parentView = parentView
    self.m_nodeList = parentView.ui.m_nodeArmysList
    self.m_lblDesc = parentView.ui.m_lblDesc
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
    self.control:getExtraArmys(self.m_uid, isAtk, function (data)
        self.m_datas = data
        self:updateView()
    end)
    return true
end

function NewMailExtraArmysNode:onEnter()
    gNotifierCenter:listen(Events.MailExtraClickArmysItem, self.onClickItem, self)
end

function NewMailExtraArmysNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

function NewMailExtraArmysNode:updateView(refresh)
    if not self.m_tabIdx then
        return
    end
    if self.m_tabIdx and self.m_tabIdx == -1 then
        return
    end
    self.m_listData = self:dealListData(self.m_datas[self.m_tabIdx])
    self:updateTabs()
    if refresh then
        self.m_tableView:reloadData()
    else
        Utils.reloadData(self.m_tableView)
    end
end

function NewMailExtraArmysNode:dealListData(list)
    -- 展开数据
    local newList = {}
    for i,v in ipairs(list) do
        if v.army_id ~= '-1' then
            table.insert(newList, v)
            if v.open then
                local childList = v.kill_list or v.loss_list or {}
                for i2,v2 in ipairs(childList) do
                    local armyId = tonumber(v2.army_id or 0)
                    if armyId>0 then
                        v2.enemyId = v.army_id
                        table.insert(newList, v2)
                    else
                        Dprint('1111')
                    end
                end
            end
        end
    end
    return newList
end

function NewMailExtraArmysNode:updateTabs()
    local dialog = {
        '360707',--=杀伤敌方战力值最高的兵种排序：
        '360709',--=损失战力值最高的兵种排序：
    }
    self.m_lblDesc:setString(getLang(dialog[self.m_tabIdx]))
end

function NewMailExtraArmysNode:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.NewBattleReport.NewMailExtraArmysCell'):create(self.m_mailInfo)
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function NewMailExtraArmysNode:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function NewMailExtraArmysNode:cellSizeForTable(tab, idx)
    local data = self.m_listData[idx+1]
    local open = data.open
    if data.rank then
        return 550, 104
    end
    return 550, 80
end

function NewMailExtraArmysNode:showTap(index)
    self.m_tabIdx = index
    self:updateView(true)
end

function NewMailExtraArmysNode:onClickItem()
    self:updateView()
end

return NewMailExtraArmysNode