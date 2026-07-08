-- @Author: yanwei
-- @Date: 2022-09-26 18:38:31
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-09-26 18:38:31
-- 内城皮肤的动画
local InnerBuildAvatar = class('InnerBuildAvatar', cc.Node)
local dxy = cc.p(45, 10)-- 这个是由于改主城大本ccb位置进行了移位导致的

function InnerBuildAvatar:create(dict)
    local node = InnerBuildAvatar.new()
    node:initNode(dict)
    return node
end

function InnerBuildAvatar:initNode(dict)
    self.m_buildingKey = dict:valueForKey('buildingKey'):getCString()
    self.m_buildInfo = FunBuildController:call("getFunbuildForLua", tonumber( self.m_buildingKey))
    self.m_statusId = tonumber(dict:valueForKey('statusId'):getCString())
    local posX = tonumber(dict:valueForKey('posX'):getCString())
    local posY = tonumber(dict:valueForKey('posY'):getCString())
    self.m_origin = cc.p(posX, posY)
    self.m_ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", self.m_statusId)
    if not self.m_ainfo then
        return
    end

    self:updateView()
end

function InnerBuildAvatar:updateView()
    local skinName = self.m_ainfo:call("getName")
    local innerSkinName =    CCCommonUtilsForLua:call("getPropById", tostring(self.m_statusId), "innerConfig") 
 
    if  not string.isNilOrEmpty(innerSkinName) then 
        skinName = innerSkinName
    end 
   
    local config =  AvatarController:getInstance():getAvatarConfigData(skinName)
    if not config then
        return
    end
    local pos = self.m_origin

 
    local mainPos = cc.p(0,0)
    local innerOffest = CCCommonUtilsForLua:call("getPropById", tostring(self.m_statusId), "innerOffest") 
    
    if not string.isNilOrEmpty(innerOffest) then
        local _pos = string.split(innerOffest, ',')
        if #_pos>=2 then
            mainPos = cc.p(tonumber(_pos[1]), tonumber(_pos[2]))
        end
    end 
    local mainpicpos = config.mainpicpos
    if not string.isNilOrEmpty(mainpicpos) then
        local _pos = string.split(mainpicpos, ',')
        if #_pos>=2 then
            mainPos = cc.p(tonumber(_pos[1]), tonumber(_pos[2]))
        end
    end
    pos.x = pos.x+mainPos.x+dxy.x
    pos.y = pos.y+mainPos.y+dxy.y
    self:setPosition(pos)
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
    if avatarShow then 

        AvatarController:getInstance():adjustNodeByConfig(skinName, avatarShow)

       
       
        if self.m_buildInfo:getProperty('type') ~= FUN_BUILD_MAIN then
            avatarShow:setScale(0.5)
        end

        local scale  = CCCommonUtilsForLua:call("getPropById", tostring(self.m_statusId), "scale9t4") 

        if not string.isNilOrEmpty(scale) then 
     
            avatarShow:setScale(avatarShow:getScale() * tonumber(scale))
        end 
       
        self:addChild(avatarShow)
    end
end

return InnerBuildAvatar