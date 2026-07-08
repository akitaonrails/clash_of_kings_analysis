local Utils = Drequire('game.formationTrain.utils.Utils')
local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuSpine = class("PaoKuSpine", PaoKuGameObjCom)
PaoKuSpine.key_name = "PaoKuSpine"

function PaoKuSpine:create(obj, param)
    local spine = PaoKuSpine.new()
    spine:init(obj, param)
    return spine
end

function PaoKuSpine:init(obj, param)
    PaoKuSpine.super.init(self, obj, param)
    if self.m_sprite then
        self:recycle()
    end
    if param.isLocal then
        self.m_sprite = self:createAnimationLocal(param.jsonPath, param.atlasPath)
        if not self.m_sprite and param.jsonNameFile and param.atlasNameFile then
            self.m_sprite = self:createAnimation(param.atlasNameFile, param.jsonNameFile)
        end
    else
        self.m_sprite = self:createAnimation(param.atlasName, param.jsonName)
    end
    self.m_isNotSpine = false
    if not self.m_sprite then
        self.m_sprite = cc.Node:create()
        self.m_isNotSpine = true
    end
    param.parentNode:addChild(self.m_sprite)
    self.m_sprite:setVisible(true)
end

function PaoKuSpine:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

function PaoKuSpine:createAnimationLocal(jsonName,atlasname)
    return Utils.createSpineLocal(jsonName,nil,atlasname)
end

function PaoKuSpine:setAnimation(name, repeatForever, callback)
    if self.m_isNotSpine then
        if callback then
            callback()
        end
        return
    end
    self.m_sprite:setAnimation(0, name, repeatForever)
    self.m_sprite:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    if callback then
        local function spineEventComplete(event)
            if callback then
                callback()
            end
        end
        self.m_sprite:registerSpineEventHandler(spineEventComplete, spEventType.SP_ANIMATION_COMPLETE)
    end
end

function PaoKuSpine:recycle()
    if not self.m_sprite then
        return
    end
    self.m_sprite:removeFromParent()
    self.m_sprite = nil
end

function PaoKuSpine:getSprite()
    return self.m_sprite
end

function PaoKuSpine:setPosition(pos)
    self.m_sprite:setPosition(pos)
end

function PaoKuSpine:setRotation(r)
    self.m_sprite:setRotation(r)
end

function PaoKuSpine:setZOrder(z)
    self.m_sprite:setZOrder(z)
end

function PaoKuSpine:setScale(s)
    self.m_sprite:setScale(s)
end

function PaoKuSpine:setAnchorPoint(p)
    self.m_sprite:setAnchorPoint(p)
end

function PaoKuSpine:getAnchorPoint()
    return self.m_sprite:getAnchorPoint()
end

function PaoKuSpine:setVisible(v)
    self.m_sprite:setVisible(v)
end

return PaoKuSpine