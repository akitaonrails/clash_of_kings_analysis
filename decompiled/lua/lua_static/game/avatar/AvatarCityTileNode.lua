-- @Author: yanwei
-- @Date: 2022-09-19 17:41:38
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-09-19 17:41:38
-- 大地图称号
local AvatarCityTileNode = class('AvatarCityTileNode', cc.Node)

function AvatarCityTileNode:create(dict)
    local node = AvatarCityTileNode.new()
    node:initView(dict)
    return node
end

function AvatarCityTileNode:initView(dict)
    local cityIndex = dict:objectForKey('cityIndex')
    cityIndex = tolua.cast(cityIndex, 'CCInteger'):getValue()

    local statusId = dict:objectForKey('statusId')
    statusId = tolua.cast(statusId, 'CCInteger'):getValue()
    Dprint('AvatarCityTileNode--', cityIndex, statusId)

    local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", statusId)
    if not ainfo then
        return
    end
    local skinName = ainfo:call("getName")
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
    if avatarShow then
        AvatarController:getInstance():adjustNodeByConfig(skinName, avatarShow)
        self:addChild(avatarShow)
    end
end

return AvatarCityTileNode