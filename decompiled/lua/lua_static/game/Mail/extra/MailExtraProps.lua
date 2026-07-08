-- @Author: yanwei
-- @Date: 2022-07-08 14:57:13
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-08 14:57:13
-- 关键属性
local MailExtraProps = class('MailExtraProps', PopupBaseView)
local MailExtraManager = require('game.Mail.extra.MailExtraManager')
local Utils = Drequire('game.formationTrain.utils.Utils')
local MailExtraPropsCell = class('MailExtraPropsCell', cc.TableViewCell)

function MailExtraProps:create(mailInfo, isAtk)
    local view = MailExtraProps.new()
    CCBLoadFile('MailExtraProps', view)
    if view:initView(mailInfo, isAtk) then
        return view
    end
end

function MailExtraProps:initView(mailInfo, isAtk)
    if not self:init(true, 0)  then
        return false
    end
    registerTouchHandler(self)
    registerNodeEventHandler(self)
    self.control = MailExtraManager:getInstance()
    self.mailInfo = mailInfo --邮件信息
    self.m_isAtk = isAtk --是否是攻击方
    self.m_uid = mailInfo:getProperty('uid')
    self.m_listData = {}
    self.m_listData2 = {}
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
    self.m_tableView2 = Utils.createTableView({parent = self.m_nodeList2, owner = self})
    self.control:getMVPValues(self.m_uid, isAtk, function (res)
        self.m_listData = res[1] or {}
        self.m_listData2 = res[2] or {}
        self.m_tableView:reloadData()
        self.m_tableView2:reloadData()

        self:updateUserName()
    end)

    self.m_titleLabel:setString(getLang('360704'))--360704=关键属性对比
    self.m_lblDesc:setString(getLang('360705'))--360705=选取攻防和守方击杀最多的士兵种类关键属性进行对比查看
    return true
end

function MailExtraProps:updateUserName()
    local user1 = self.mailInfo:getProperty('attUser')
    user1 = dictToLuaTable(user1)
    local user2 = self.mailInfo:getProperty('defUser')
    user2 = dictToLuaTable(user2)
    if not self.m_isAtk then
        local temp = user1
        user1 = user2
        user2 = temp 
    end
    self.m_lblName1:setString(user1.name)
    self.m_lblName2:setString(user2.name)
end

function MailExtraProps:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = MailExtraPropsCell:create()
    end
    if tab == self.m_tableView then
        cell:refreshCell(self.m_listData[idx+1], idx)
    else
        cell:refreshCell(self.m_listData2[idx+1], idx)
    end
    return cell
end

function MailExtraProps:numberOfCellsInTableView(tab)
    if tab == self.m_tableView then
        return #self.m_listData
    end
    return #self.m_listData2
end

function MailExtraProps:cellSizeForTable(tab, idx)
    return 264, 40
end

function MailExtraProps:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function MailExtraProps:onTouchBegan(x, y)
	return true
end

function MailExtraProps:onTouchMoved(x, y)
end

function MailExtraProps:onTouchEnded(x, y)
	if (not isTouchInside(self.m_widget, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

function MailExtraProps:onEnter()
    -- body
end

function MailExtraProps:onExit()
    -- body
end

----------MailExtraPropsCell---------
function MailExtraPropsCell:create()
    local cell = MailExtraPropsCell.new()
    CCBLoadFile('MailExtraPropsCell', cell)
    cell:initView()
    return cell
end

function MailExtraPropsCell:initView()
    
end

function MailExtraPropsCell:refreshCell(info, idx)
    -- body
    self.m_labelKey:setString(getLang(info.name))

    local _mark = ""
    if info.mark == 1 then
        _mark = "-"
    elseif info.mark == 2 then
        _mark = "+"
    end

    local _type = ""
    if info.type == 0 then
        _type = "%"
    end
    self.m_labelValue:setString(table.concat({_mark, math.ceil(info.value), _type}, ''))
end

return MailExtraProps