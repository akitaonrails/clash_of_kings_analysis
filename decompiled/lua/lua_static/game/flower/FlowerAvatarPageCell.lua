local FlowerAvatarPageCell = class("FlowerAvatarPageCell",cc.TableViewCell)

function FlowerAvatarPageCell:ctor(data)
    self.m_castleNode = cc.Node:create()
    self:addChild(self.m_castleNode)

    self:refresh(data)
end

function FlowerAvatarPageCell:refresh(data)
    --城堡信息k1
    self.castleName = splitString(data.k1, "|")
    --城堡位置k2
    self.castPosition = splitString(data.k2, "|")
    --城堡缩放k3
    self.scaleNum = splitString(data.k3, "|")

    local function addAvatar(castleName, castPosition, scaleNum, node)
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(castleName)
        node:addChild(avatarShow)
        if castPosition ~= "" then
            local pos = string.split(castPosition,";")
            avatarShow:setPosition(ccp(pos[1],pos[2]))
        end

        avatarShow:setScale(scaleNum)
    end
    
    self.m_castleNode:removeAllChildren()

    if self.castleName and #self.castleName > 0 then
        for index, castleName in ipairs(self.castleName) do
            local showNode = cc.Node:create()
            self.m_castleNode:addChild(showNode)

            local castPosition = self.castPosition[index] or ""
            local scaleNum = self.scaleNum[index] or 1

            addAvatar(castleName, castPosition, scaleNum, showNode)
        end			
    end
end

return FlowerAvatarPageCell