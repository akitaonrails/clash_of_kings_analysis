--英雄bp皮肤奖励预览图
local HeroBPClothView = class("HeroBPClothView", function()
    return PopupBaseView:create() 
end)
function HeroBPClothView:create(data)
   local node = HeroBPClothView.new()
    utils.getExtendClass( 'Template_ui' ):create(node,data.ccbi,0,nil,true,{'onClickBack'})
    if node:initNode(data) then 
        return node 
    end
end


function HeroBPClothView:initNode( data )
    self:initBase(data)
	return true
end

function HeroBPClothView:initBase(data)  
   if  data.heroId  then
        --展示皮肤图片
        self:showHeroSkin(data.heroId,data.id)
   else
        --展示城堡行军队列
        self:showVirtualWorld(data.id)
    end
    self.ui.m_subTitle:setString(data.name)
    self.ui.m_avatarDesc:setString(data.desc)
end
--行军队列
function HeroBPClothView:showVirtualWorld( itemId )
    -- body
    local ainfo = AvatarController:call("getAvatarInfoByGoodsId", atoi(itemId))
    if not ainfo then 
        return
    end

    local avatarType = ainfo:call("getAvatarType")
   

    if ainfo:call("isResOk") == false then
        -- E100091=领主大人，资源下载中，请稍后尝试操作。
         CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"), 3, 0, true)
    end
    if not self.virtualWorld then
        local arr = CCArray:create()
        arr:addObject(CCInteger:create(atoi(itemId)))
        self.virtualWorld = VirtualWorld:call("createForLua", arr)
        self.virtualWorld:setPosition(-50, -480)
        self.ui.m_castleNode:addChild(self.virtualWorld)
    else
        CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(itemId)))
    end
end
function HeroBPClothView:showHeroSkin(heroId,skinId)
    CCLoadSprite:call("loadDynamicResourceByName", string.format("hero_skin_%s", heroId))
    local skinManager = require("game.hero.HeroSkinManager").getInstance()
    local skinList= skinManager:getHeroSkinList(heroId)
    local skinData = table.find(skinList,function(cur)
        return skinId == cur.id
    end)
    if not skinData then return end
    self.ui.m_castleNode:removeAllChildren()
    local bg = string.format("%s.png", skinData.heroBg or "")
    local picBg = CCLoadSprite:call("createScale9Sprite", bg)
    self.ui.m_castleNode:addChild(picBg)
    local hero = string.format("%s.png", skinData.hero or "")
    if skinData.hero_spine and skinData.hero_spine ~= "" then
        local spine = splitString(skinData.hero_spine, "|")
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_json = rootPath..tostring(spine[1])..".json"
        local skin_file = rootPath..tostring(spine[2])..".atlas"
        local marginx = atoi(spine[3])
        local marginy = atoi(spine[4])
        local scale = spine[5] and atoi(spine[5]) or 1
        if cc.FileUtils:getInstance():isFileExist(skin_json) then
            local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if animationObj then
                animationObj:setAnimation(0, "animation", true)
                animationObj:setContentSize(cc.size(640, 1136))
                animationObj:setScale(scale)
                spriteHero = animationObj
                spriteHero:setPosition(marginx, marginy)
                spriteHero:setAnchorPoint(ccp(0.5, 0.5))
                spriteHero:ignoreAnchorPointForPosition(false)
                self.ui.m_castleNode:addChild(spriteHero)
                self.ui.m_castleNode:setPositionX(320)
            end
        end
    else
        local heroSprName = SpecialDynamicResController:call("getInstance"):call("getSpecialImage", skinData.hero)..".png"
        local spriteHero = CCLoadSprite:createSprite(heroSprName)
        spriteHero:setOpacity(120)
        spriteHero:runAction(cc.FadeIn:create(0.3))
        self.ui.m_castleNode:addChild(spriteHero)
        self.ui.m_castleNode:setPositionX(320)
    end



    local tblQuad = {}
    local quad = splitString(skinData.quad, "|")
    local quadPos = splitString(skinData.quadPos, "|")
    if #quad == #quadPos then
        for index = 1, #quad do
            local pslot = splitString(quadPos[index], ",")
            if #pslot == 2 then
                table.insert(tblQuad, {
                    name = quad[index],
                    pos = ccp(atoi(pslot[1]), atoi(pslot[2]))
                })
            end
        end
    end
    local skinPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/hero_skin_particle/"
    for _, value in ipairs(tblQuad) do
        local par = ParticleController:call("createParticleForLua", skinPath .. value.name)
        par:setContentSize(cc.size(600, 600))
        par:setPosition(value.pos)
        self.ui.m_castleNode:addChild(par)
    end
end

function HeroBPClothView:onEnter( )
end

function HeroBPClothView:onExit( )
end

function HeroBPClothView:onClickBack()
    PopupViewController:call("removePopupView", self)
end

return HeroBPClothView