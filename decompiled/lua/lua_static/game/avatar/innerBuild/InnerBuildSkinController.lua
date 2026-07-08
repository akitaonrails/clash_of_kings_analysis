-- @Author: yanwei
-- @Date: 2022-09-26 18:29:42
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-09-26 18:29:42
-- 内城皮肤
local InnerBuildSkinController = class('InnerBuildSkinController')

local instance = nil

function InnerBuildSkinController:getInstance()
    if not instance then
        instance = InnerBuildSkinController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
    end
    return instance
end

function InnerBuildSkinController:purge()
    instance = nil
end

function InnerBuildSkinController:ctor()
    
end

function InnerBuildSkinController:dealInnerBuildSkin(dict, newKey)
    -- 处理c++消息
    if newKey == 'create' then
        local parent = dict:objectForKey('parentNode')
        local avatar = Drequire('game.avatar.innerBuild.InnerBuildAvatar'):create(dict)
        if avatar and parent then
            parent:addChild(avatar)
        end
    end
end

return InnerBuildSkinController