--宠物召唤 选择的石头item
local NCPetConTractSelectItem = class("NCPetConTractSelectItem",function()
    return CCTableViewCell:new() 
end)

function NCPetConTractSelectItem:create()
    local view = NCPetConTractSelectItem.new()
    view.ctrl = require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl").getInstance()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetConTractSelectItem.ccbi",0,nil,true, {})
    return view
end
function NCPetConTractSelectItem:refreshCell( itemId, idx )
   self.itemId = itemId
   
    --名字
    local name =  CCCommonUtilsForLua:call("getPropByIdGroup","goods",itemId,"name")
    self.ui.m_lbName:setString(getLang(name))  
    --数量
    local count = getToolCount(itemId)
    self.ui.m_lbNum:setString("x"..count)
    
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",itemId,"icon")
    local sf = CCLoadSprite:call("getSF", iconName..".png")
    self.ui.m_sprItem:setSpriteFrame(sf)
    local isLimit,isSpecial =  self.ctrl:isLimitSpecial(itemId)
   
    -- --置灰
     self:setGray(not isLimit and isSpecial ) 
     
end

function NCPetConTractSelectItem:setGray(is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprItem, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprBg, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_lbName, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_lbNum, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprTiao, is)
end
function NCPetConTractSelectItem:getItemId()
    return self.itemId
end

function NCPetConTractSelectItem:setFirstAnimation()
    --首次解锁特效
    if self.ctrl.firstUnlockLookup and self.ctrl.firstUnlockLookup[tostring(self.itemId)] then
        self:showUnlockEffect()
    end
end

function NCPetConTractSelectItem:showUnlockEffect()
    if self.unlockEffect then
        self.unlockEffect:setVisible(false)
        return
    end
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/guideCircle.json"
    local _spineAtlas = _rootPath .. "sk_guideCircle.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "animation", false)
            animationObj:setScale(0.5)
            self.unlockEffect = animationObj
            self:addChild(self.unlockEffect)
            if self.ui.m_sprItem then
                local size = self.ui.m_sprItem:getContentSize()
                local centerInWorld = self.ui.m_sprItem:convertToWorldSpace(cc.p(size.width * 0.5, size.height * 0.5))
                local centerInParent = self:convertToNodeSpace(centerInWorld)
                self.unlockEffect:setPosition(centerInParent)
            end
        end
    end
end

return NCPetConTractSelectItem
