local InviteFriendsListNode1 = class("InviteFriendsListNode1",cc.Layer)

local FriendsNode2 = Drequire("game.callFriends_v2.inviteFriends.InviteFriendsListNode2")

--联盟阶级
local AllianceRank = {
    [1]={title="115100", spr="Alliance_R1.png"},
    [2]={title="115101", spr="Alliance_R2.png"},
    [3]={title="115102", spr="Alliance_R3.png"},
    [4]={title="115103", spr="Alliance_R4.png"},
    [5]={title="115104", spr="Alliance_R5.png"},
}

function InviteFriendsListNode1:create()
    local cell = InviteFriendsListNode1.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"InviteFriendsListNode1.ccbi",0,viewSize,true,{})
    return cell
end

function InviteFriendsListNode1:setType(type)
    self.type = type
    if type == 1 then
        self.ui.m_allyNode:setVisible(true)
        local node = self:getChildByTag(10)
        if node then
            node:setVisible(false)
        end
    else
        self.ui.m_allyNode:setVisible(false)
        local node = self:getChildByTag(10)
        if node then
            node:setVisible(true)
        else
            node = FriendsNode2:create()
            node:setTag(10)
            node:setPositionY(90)
            self:addChild(node)
        end
    end
end

function InviteFriendsListNode1:refreshCell(info , idx)
    if self.type == 2 then
        local node = self:getChildByTag(10)
        node:refreshCell(info, idx)
        return
    end
    local rank = tonumber(info[1].rank) or 1
    self.ui.m_rankTitle:setString(getLang(AllianceRank[rank].title))
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(AllianceRank[rank].spr)
    if frame then
        self.ui.m_rankSpr:setSpriteFrame(frame)
    end

    local num = #info
    local offset_y = 90*num
    self.ui.m_allyNode:setPositionY(73 + offset_y)
    offset_y = 10
    self.ui.m_listNode:removeAllChildren()
    for i=1,num do
        local cell = FriendsNode2:create()
        self.ui.m_listNode:addChild(cell)
        cell:setPositionY(offset_y)
        cell:refreshCell(info[i],idx)
        offset_y = offset_y - 90
    end

end


return InviteFriendsListNode1