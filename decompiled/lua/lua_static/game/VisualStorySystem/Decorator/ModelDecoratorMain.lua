--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         装饰器 组合 入口                                      *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

--专为action准备的扩展公共接口
decutils = {}

--[[********************************************************************************************
 * convPixelPointConfig -- 将像素位置配置文件转换为ccpoint                                         *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 配置格式x;y;offsetX;offsetY                                                    *
 *                                                                                             *
 *=============================================================================================]]
function decutils.convPixelPointConfig(config)
    local xyof = string.split(config, ";")
    local x    = tonumber(xyof[1])
    local y    = tonumber(xyof[2])
    if xyof[3] then 
        x = x + tonumber(xyof[3])
    end
    if xyof[4] then
        y = y + tonumber(xyof[4])
    end
    return ccp(x, y)
end

--[[********************************************************************************************
 * convPercentagePointConfig -- 将屏幕像素百分比位置配置文件转换为ccpoint                            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 配置格式x百分比;y百分比;offsetX;offsetY                                          *
 *                                                                                             *
 *=============================================================================================]]
function decutils.convPercentagePointConfig(config)
    local xyPerc  = string.split(config, ";")
    local winSize = cc.Director:getInstance():getIFWinSize()
    local x       = winSize.width  * tonumber( xyPerc[1] ) / 100
    local y       = winSize.height * tonumber( xyPerc[2] ) / 100
    if xyPerc[3] then 
        x = x + tonumber(xyPerc[3])
    end
    if xyPerc[4] then
        y = y + tonumber(xyPerc[4])
    end

    return ccp(x, y)
end

--[[********************************************************************************************
 * convPointByConfig -- 将配置文件转换为ccpoint                                                   *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 配置格式type:0左下1左上2右上3右下;offsetX;offsetY                                 *
 *                                                                                             *
 *=============================================================================================]]
 function decutils.convPointByConfig(config)
    local xyPerc  = string.split(config, ";")
    local winSize = getWinSize()
    local x = tonumber( xyPerc[2] )
    local y = tonumber( xyPerc[3] )
    if xyPerc[1] == "1" then
        y = winSize.height - tonumber( xyPerc[3] )
    elseif xyPerc[1] == "2" then
        x = winSize.width - tonumber( xyPerc[2] )
        y = winSize.height - tonumber( xyPerc[3] )
    elseif xyPerc[1] == "3" then
        x = winSize.width - tonumber( xyPerc[2] )
    end
    return ccp(x, y)
end

--[[********************************************************************************************
 * convTileConfigToTile -- 将tile位置配置文件转换为ccpoint，ccpoint为格子行列                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 配置格式row;line;格子X偏移;格子Y偏移                                              *
 *               如row 字段值为 cityX，则取值玩家外城主要格子x                                       *
 *               如line字段值为 cityY，则取值玩家外城主要格子y                                       *
 *               格子偏移 主要用于city坐标，动态获取玩家坐标后，进行格子行列的偏移操作                    *
 *                                                                                             *
 *=============================================================================================]]
function decutils.convTileConfigToTile(config)
    local xyof  = string.split(config, ";")
    local selfP = WorldController:call("getInstance"):getProperty("selfPoint")
    local x = ""
    if xyof[1] == "cityX" then 
        x = selfP.x
    else
        x = tonumber(xyof[1])
    end
    local y = ""
    if xyof[2] == "cityY" then 
        y = selfP.y
    else
        y = tonumber(xyof[2])
    end
    if xyof[3] then 
        x = x + tonumber(xyof[3])
    end

    if xyof[4] then
        y = y + tonumber(xyof[4])
    end
    return ccp(x, y)
end

--[[********************************************************************************************
 * convTileConfigToPoint -- 将tile位置配置文件转换为ccpoint，ccpoint为像素位置                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 配置格式row;line;offsetX;offsetY                                               *
 *               如row 字段值为 cityX，则取值玩家外城主要格子x                                       *
 *               如line字段值为 cityY，则取值玩家外城主要格子y                                       *
 *                                                                                             *
 *=============================================================================================]]
function decutils.convTileConfigToPoint(config)
    local xyof  = string.split(config, ";")
    local selfP = WorldController:call("getInstance"):getProperty("selfPoint")
    local x = ""
    if xyof[1] == "cityX" then 
        x = selfP.x
    else
        x = tonumber(xyof[1])
    end
    local y = ""
    if xyof[2] == "cityY" then 
        y = selfP.y
    else
        y = tonumber(xyof[2])
    end
    local point = WorldController:call( "getViewPointByTilePoint", ccp(x, y) )
    if xyof[3] then 
        point.x = point.x + tonumber(xyof[3])
    end

    if xyof[4] then
        point.y = point.y + tonumber(xyof[4])
    end
    return point
end

--[[********************************************************************************************
 * createAnim -- 创建动画                                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 动画配置文件, 数据来源于 luaxml_script_effect 和 luaxml_script_npc 两张表          *
 *               如动画type 为1， 则通过spine相关脚本直接创建动画                                    *
 *               如动画type 为2， 则通过avatar城堡皮肤机制创建动画                                   *
 *                                                                                             *
 *=============================================================================================]]
function decutils.createAnim(config)
    local type = config.type
    if type == '1' then
        return decutils.createAnimationMonster(config)
    elseif type == '2' then
        return decutils.createAnimationSkin(config)
    end
end

--[[********************************************************************************************
 * createAnimationMonster -- 通过spine相关脚本直接创建动画                                         *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 动画配置文件                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function decutils.createAnimationMonster(config)
    -- spine野怪
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local smallpackname = config.smallpackname
    local skinname = config.skinname
    local actname = config.animation
    local atlasname = config.atlasname
    if not DynamicResourceController2:call("checkDynamicResource", smallpackname) then
        DynamicResourceController2:call("bringFront", smallpackname)
        -- 默认形象
    end
    local spine = Utils.createSpine( skinname,actname,atlasname )
    return spine
end

--[[********************************************************************************************
 * createAnimationSkin -- 通过avatar城堡皮肤机制创建动画                                           *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 动画配置文件                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function decutils.createAnimationSkin(config)
    -- spine皮肤
    local skinconfig = config.skinconfig
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinconfig)
    return avatarShow
end


--[[********************************************************************************************
 * createBubble -- 将像素位置配置文件转换为ccpoint                                         *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 配置格式x;y;offsetX;offsetY                                                    *
 *                                                                                             *
 *=============================================================================================]]
function decutils.createBubble(bubbleData,time)
      CCLoadSprite:call("doResourceByCommonIndex", 888, true)
     local setBubbleBg = function(bg9Sprite, textLabel, padding)
            padding = {left=10, right=10, top=10, bottom=10}
            local textSize = textLabel:getContentSize()
            textSize.width = math.max(textSize.width, 1)
            textSize.height = math.max(textSize.height, 1)

            local bgWidth = textSize.width + padding.left + padding.right
            local bgHeight = textSize.height + padding.top + padding.bottom
            bg9Sprite:setContentSize(cc.size(bgWidth, bgHeight))
    end
    
    local getBubble1 = function(bubbleData,time)
        local  root =  CCNode:create()

        local label0 = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(400,0))
        label0:setAnchorPoint(cc.p(0.5,0.5))
        label0:setString(getLang(bubbleData.dialog)) 
        label0:setColor(cc.c3b(0,0,0))
        root:addChild(label0,1)

        local layerBg = CCLoadSprite:call("createScale9Sprite", "guide_bg_05.png")
        layerBg:setAnchorPoint(cc.p(0.5,0.5))
        root:addChild(layerBg,0)
        setBubbleBg(layerBg, label0)
       
       if time > 0 then
            root:runAction(cc.Sequence:create(cc.DelayTime:create(time), cc.CallFunc:create(function() 
            root:stopAllActions()
            root:removeFromParent()
            end)))
        end 
        return root
    end

    local getBubble3 = function(bubbleData,time)
        
        local  root =  CCNode:create()

        local picName = bubbleData.emoji..".png"
        local pic = CCLoadSprite:call("createSprite",picName)
        pic:setAnchorPoint(cc.p(0.5,0.5))
        root:addChild(pic)
        if time > 0 then
            root:runAction(cc.Sequence:create(cc.DelayTime:create(time), cc.CallFunc:create(function() 
            root:stopAllActions()
            root:removeFromParent()
            end)))
        end 
        return root
    end
     
    local getBubble2 = function(bubbleData,time)
        local  root =  CCNode:create()

        local label0 = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(400,0))
        label0:setAnchorPoint(cc.p(0.5,0.5))
        --label0:setString(getLang("145003")) 
        label0:setString(getLang(bubbleData.dialog)) 
        label0:setColor(cc.c3b(0,0,0))
        root:addChild(label0,1)

        local layerBg = CCLoadSprite:call("createScale9Sprite", "guide_bg_06.png")
        layerBg:setAnchorPoint(cc.p(0.5,0.5))
        root:addChild(layerBg,0)
        setBubbleBg(layerBg, label0) 

        local picName = bubbleData.pic..".png"
        local pic = CCLoadSprite:call("createSprite",picName)
        pic:setAnchorPoint(cc.p(0.5,0.5))
        pic:setPositionX( - layerBg:getContentSize().width * 0.5 )
        root:addChild(pic)


       if time > 0 then
            root:runAction(cc.Sequence:create(cc.DelayTime:create(time), cc.CallFunc:create(function() 
            root:stopAllActions()
            root:removeFromParent()
            end)))
        end 
        return root
    end

    if bubbleData.type == '1' then
        return getBubble1(bubbleData,time)
    elseif bubbleData.type == '2' then
        return getBubble2(bubbleData,time)
    elseif bubbleData.type == '3' then
        return getBubble3(bubbleData,time)
    end
end

local ModelDecoratorMain = class("ModelDecoratorMain")

--[[********************************************************************************************
 * init -- 注入所有外部装饰器                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function ModelDecoratorMain:init()
    self:registerAllActorFinder()
end

--[[********************************************************************************************
 * registerAllActorFinder -- 注入所有Actor查找器                                                 *
 *                                                                                             *
 *=============================================================================================]]
function ModelDecoratorMain:registerAllActorFinder()
    self.npcc = require( "game.VisualStorySystem.Decorator.NPCCActorFinder"    ).new()
    self.npcm = require( "game.VisualStorySystem.Decorator.NPCMActorFinder"    ).new()
    self.camc = require( "game.VisualStorySystem.Decorator.CameraCActorFinder" ).new()
    self.camm = require( "game.VisualStorySystem.Decorator.CameraMActorFinder" ).new()
    self.effc = require( "game.VisualStorySystem.Decorator.EffectCActorFinder" ).new()
    self.effm = require( "game.VisualStorySystem.Decorator.EffectMActorFinder" ).new()
    self.plot = require( "game.VisualStorySystem.Decorator.PlotActorFinder"    ).new()
    self.arow = require( "game.VisualStorySystem.Decorator.ArrowActorFinder"   ).new()
    self.area = require( "game.VisualStorySystem.Decorator.AreaActorFinder"    ).new()
    self.play = require( "game.VisualStorySystem.Decorator.PlayerActorFinder"  ).new()
    self.maui = require( "game.VisualStorySystem.Decorator.MainUIActorFinder"  ).new()
    self.budc = require( "game.VisualStorySystem.Decorator.BuildCFinder"       ).new()
    self.efui = require( "game.VisualStorySystem.Decorator.EffectUIFinder"     ).new()
    self.mapm = require( "game.VisualStorySystem.Decorator.MapMActorFinder"    ).new()
    self.evet = require( "game.VisualStorySystem.Decorator.EventActorFinder"   ).new()
    self.bisy = require( "game.VisualStorySystem.Decorator.BIActorFinder"      ).new()

    local sys = LuaScriptGuideController:getInstance().sys
    sys:registerActorFinder( "Npc_C",    function(actor) return self.npcc:find(actor) end)
    sys:registerActorFinder( "Npc_M",    function(actor) return self.npcm:find(actor) end)
    sys:registerActorFinder( "Camera_C", function(actor) return self.camc:find(actor) end)
    sys:registerActorFinder( "Camera_M", function(actor) return self.camm:find(actor) end)
    sys:registerActorFinder( "Effect_C", function(actor) return self.effc:find(actor) end)
    sys:registerActorFinder( "Effect_M", function(actor) return self.effm:find(actor) end)
    sys:registerActorFinder( "Plot",     function(actor) return self.plot:find(actor) end)
    sys:registerActorFinder( "Arrow",    function(actor) return self.arow:find(actor) end)
    sys:registerActorFinder( "Area",     function(actor) return self.area:find(actor) end)
    sys:registerActorFinder( "Player",   function(actor) return self.play:find(actor) end)
    sys:registerActorFinder( "MainUI",   function(actor) return self.maui:find(actor) end)
    sys:registerActorFinder( "Build_C",  function(actor) return self.budc:find(actor) end)
    sys:registerActorFinder( "EffectUI", function(actor) return self.efui:find(actor) end)
    sys:registerActorFinder( "Map_M",    function(actor) return self.mapm:find(actor) end)
    sys:registerActorFinder( "Event",    function(actor) return self.evet:find(actor) end)
    sys:registerActorFinder( "BI",       function(actor) return self.bisy:find(actor) end)
end

return ModelDecoratorMain