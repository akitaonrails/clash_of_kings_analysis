-- @Author: yanwei
-- @Date: 2022-07-08 14:19:17
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-08 14:19:17
-- 战报最佳、最差兵种展示
local MailExtraArmys = class('MailExtraArmys', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local MailExtraManager = require('game.Mail.extra.MailExtraManager')

function MailExtraArmys:create(mailInfo, isAtk)
    local view = MailExtraArmys.new()
    CCBLoadFile('MailExtraArmys', view)
    if view:initView(mailInfo, isAtk) then
        return view
    end
end

function MailExtraArmys:initView(mailInfo, isAtk)
    if not self:init(true, 0)  then
        return false
    end
    registerTouchHandler(self)
    registerNodeEventHandler(self)
    self.m_mailInfo = mailInfo
    self.m_isAtk = isAtk
    self.m_uid = mailInfo:getProperty('uid')
    self.control = MailExtraManager:getInstance()
    self.m_datas = {{},{}}
    self.m_listData = {}
    self.m_tabIdx = 1
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
    self.control:getExtraArmys(self.m_uid, isAtk, function (data)
        self.m_datas = data
        self:updateView()
    end)

    self.m_lblTab1:setString(getLang('360706'))--360706=击杀排序
    self.m_lblTab2:setString(getLang('360708'))--360708=损失排序
    return true
end

function MailExtraArmys:updateView(refresh)
    self.m_listData = self:dealListData(self.m_datas[self.m_tabIdx])
    self:updateTabs()
    if refresh then
        self.m_tableView:reloadData()
    else
        Utils.reloadData(self.m_tableView)
    end
end

function MailExtraArmys:dealListData(list)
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

function MailExtraArmys:updateTabs()
    local dialog = {
        '360707',--=杀伤敌方战力值最高的兵种排序：
        '360709',--=损失战力值最高的兵种排序：
    }
    self.m_lblDesc:setString(getLang(dialog[self.m_tabIdx]))
    for i = 1, 2 do
        self['m_switchBtn'..i]:setEnabled(self.m_tabIdx ~= i)
    end
end

function MailExtraArmys:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.Mail.extra.MailExtraArmysCell'):create(self.m_mailInfo)
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function MailExtraArmys:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function MailExtraArmys:cellSizeForTable(tab, idx)
    local data = self.m_listData[idx+1]
    local open = data.open
    if data.rank then
        return 550, 104
    end
    return 550, 80
end

function MailExtraArmys:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function MailExtraArmys:onTouchBegan(x, y)
	return true
end

function MailExtraArmys:onTouchMoved(x, y)
end

function MailExtraArmys:onTouchEnded(x, y)
	if (not isTouchInside(self.m_widget, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

function MailExtraArmys:onSwitch1Click()
    self.m_tabIdx = 1
    self:updateView(true)
end

function MailExtraArmys:onSwitch2Click()
    self.m_tabIdx = 2
    self:updateView(true)
end


function MailExtraArmys:onClickItem()
    -- 点击cell
    self:updateView()
end

function MailExtraArmys:onEnter()
    -- body
    gNotifierCenter:listen(Events.MailExtraClickArmysItem, self.onClickItem, self)
end

function MailExtraArmys:onExit()
    -- body
    gNotifierCenter:ignoreScope(self)
end

return MailExtraArmys