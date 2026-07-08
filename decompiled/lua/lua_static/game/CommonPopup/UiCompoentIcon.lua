-- @Author: tangwen
-- @Date:   2019-12-03 21:34:44
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-16 15:51:58

-- 主界面按钮基类
local UiCompoentIcon = class("UiCompoentIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function UiCompoentIcon.create(iconSize, contentSize)
    local view = UiCompoentIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function UiCompoentIcon:initView(iconSize, contentSize)
    self.iconSize = iconSize 
    return true
end
--主界面图标统一规范 icon背景和尺寸统一，文字底统一文字到小统一，根据iconType统一
--iconType=1右上,图标整体尺寸80*80
--iconType=6右上靠内第二列，图标整体尺寸80*80
function UiCompoentIcon:setIconUI(iconSize,iconType,param)
    iconType = iconType or 6
    local bgName = ""--icon背景
    local textBg = ""--文字背景
    local bgSize = 0 -- 背景尺寸
   
    if iconType == 6 then
        bgName = "new_iconBg"
        textBg = "frame_02png"
        bgSize = 80
    elseif iconType == 1 then
        bgName = "icon_BG"
        textBg = "technology_11"
        bgSize = 80/0.875-- UiCompoentLuaLayer iconType=1设置图标缩放0.875
    end
    self:setScale(1)
    self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
    local posX =  iconSize.width/2
    local posY =  iconSize.height/2

    local bg = CCLoadSprite:createSprite(bgName..".png")
	bg:setPosition(ccp(posX, posY))
    self:addChild(bg,1)
    CCCommonUtilsForLua:call("setSpriteMaxSize", bg, bgSize, true)
   
    local icon = getSafeSprite(param.iconName..".png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(posX, posY))
    self:addChild(icon,1)
    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, bgSize, true)
    
    if param.labelName then
        --标题背景
        local labelName = cc.Marquee:createEasy(param.labelName, {x=0, y=0, width =  bgSize, height=25}, 18, 8)
        labelName:setPosition(ccp(posX,  0))
        labelName:setAnchorPoint(ccp(0.5, 0))
        icon:addChild(labelName, 2)
        local labelBg = CCLoadSprite:call("createSprite", textBg..".png")
		labelBg:setAnchorPoint(ccp(0.5,0))
        labelBg:setPosition(ccp(posX,  0))
        labelBg:setScale(bgSize/labelBg:getContentSize().width,25/labelBg:getContentSize().height)
        icon:addChild(labelBg,1)
    end
    if param.defaultPar then
        for i = 0, 2 do
            local resName = string.format("QueueGlow_%d", i)
            local particle = ParticleController:call("createParticle", resName)
            if particle then
                self:addChild(particle,1)
                particle:setPosition(ccp(posX, posY))
            end
        end
    end
end

function UiCompoentIcon:onEnter()
end

function UiCompoentIcon:onExit()
end

function UiCompoentIcon:updateUI()
end

function UiCompoentIcon:touchEvent()
end

function UiCompoentIcon:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function UiCompoentIcon:onSceneChanged(sceneId)
end

function UiCompoentIcon:tryListenEvent( ... )
	
end

return UiCompoentIcon