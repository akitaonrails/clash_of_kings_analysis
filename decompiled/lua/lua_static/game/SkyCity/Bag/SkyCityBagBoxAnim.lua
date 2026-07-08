

local SkyCityBagBoxAnim = class("SkyCityBagBoxAnim",
function()
    return PopupBaseView:create()
end
)

function SkyCityBagBoxAnim:create(data, toolInfo)
    local view = SkyCityBagBoxAnim.new()
    Drequire("game.SkyCity.Bag.SkyCityBagBoxAnim_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

function SkyCityBagBoxAnim:initView(data)
    local itemId = data.itemId
    local reward = data.itemEffectObj.reward
    local goods = {}
    local Ornaments = {}
    local TempOrnaments = {}
    local overMaxStr = ""
    local bestOrnament = nil
    self.ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    for _, v in pairs(reward) do
        if v.type == "7" then --道具
            local goodsInfo = ToolController:call("getToolInfoForLua", atoi(v.value.itemId))
            if goodsInfo then 
                local itemCount = goodsInfo:call("getCNT")
                local good = {}
                good.id = v.value.itemId
                good.count = atoi(v.value.count) - itemCount
                good.name = goodsInfo:call("getName")
                local color = goodsInfo:getProperty("color")
                good.bgPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
                good.iconPath = goodsInfo:getProperty("icon") .. ".png"
                table.insert(goods, good)
            end
            ToolController:call("addTool", atoi(v.value.itemId), atoi(v.value.count), v.value.uuid)
        end
        if v.type == "44" then --装饰品
            local config = self.ctl:findConfigById(v.value.configId)
            local ornamentData = self.ctl:findOrnamentDataByUUID(v.value.uuid)
            local curCount = ornamentData and ornamentData.count or 0
            local addNum = v.value.addNum and tonumber(v.value.addNum) or 1
            if TempOrnaments[v.value.configId] ~= nil then 
                TempOrnaments[v.value.configId].count = TempOrnaments[v.value.configId].count + addNum
            else
                local ornament = {}
                ornament.count = addNum
                ornament.name = getLang(config.name)
                ornament.quality = atoi(config.quality)
                ornament.bgPath = CCCommonUtilsForLua:call("getToolBgByColor", atoi(config.quality))
                ornament.iconPath = config.icon .. ".png"
                ornament.img = config.img .. ".png"
                ornament.scale = 1
                ornament.offsetX = 0
                ornament.offsetY = 0
                if config.animoffset then 
                    local offset = string.split(config.animoffset, ";")
                    ornament.scale = tonumber(offset[1])
                    ornament.offsetX = tonumber(offset[2])
                    ornament.offsetY = tonumber(offset[3])
                end
                ornament.honor = self.ctl:findLevelConfigByLevel(config.init_level)
                table.insert(Ornaments, ornament)
                TempOrnaments[v.value.configId] = ornament
                if bestOrnament == nil or bestOrnament.quality < ornament.quality then 
                    bestOrnament = ornament
                end
            end
           
            if not string.isNilOrEmpty(v.value.overMax) and tonumber(v.value.overMax) > 0 then
                local preStr = string.isNilOrEmpty(overMaxStr) and "" or ","
                local oneStr = getLang('52691731',v.value.level,getLang(config.name))
                overMaxStr = string.format("%s%s%s",overMaxStr,preStr,oneStr)
            end
        end
    end

    for _, v in pairs(goods) do
        table.insert(Ornaments, v)
    end
    -- dump(Ornaments,"Ornaments---")
    if bestOrnament == nil then 
        self:showFTChestUseView(Ornaments, overMaxStr)
        return
    end

    local Utils = Drequire('game.formationTrain.utils.Utils')
    local qualityArr = {"lv","lan","zi","cheng","jin"}
    local aniPreId = (itemId ~= "36013153" and itemId ~= "36013542") and "36013152" or itemId
    local actname = aniPreId.."_"..qualityArr[bestOrnament.quality]
    local skinname = "tiankongjiayuan_kaixiang"
    local atlasname = "sk_tiankongjiayuan_kaixiang"
    local isReady,json,atlas = Utils.isSpineResReady( skinname, atlasname )
    if not isReady then
        self:showFTChestUseView(Ornaments, overMaxStr)
        return
    end

    local animationObj = IFSkeletonAnimation:call("create", json, atlas)
    if not animationObj then 
        self:showFTChestUseView(Ornaments, overMaxStr)
        return 
    end

    local layer = self
    local winSize = cc.Director:getInstance():getIFWinSize()
    animationObj:setToSetupPose()
    animationObj:setAnimation(0, actname, false)
    animationObj:setPosition(ccp(320, winSize.height/2+20))
    layer:addChild(animationObj)

    animationObj:runAction(utils.getDelayAction(1.8, function (  )
        local iconSpr = CCLoadSprite:createSprite(bestOrnament.img)
        layer:addChild(iconSpr)
        iconSpr:setScale(bestOrnament.scale)
        iconSpr:setAnchorPoint(cc.p(0.5, 0.5))
        iconSpr:setPosition(ccp(320+bestOrnament.offsetX, winSize.height/2+bestOrnament.offsetY))

        local iconSize = iconSpr:getContentSize()
        local nameY = winSize.height/2 - iconSize.height/2 - 100
        local nameLabel = cc.Label:createWithSystemFont(bestOrnament.name, "Helvetica", 28, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(255, 255, 255))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        layer:addChild(nameLabel)
        nameLabel:setPosition(ccp(320, nameY))

        local honorLabel = cc.Label:createWithSystemFont(CC_CMDITOA(atoi(bestOrnament.honor)), "Helvetica", 28, cc.size(0.0,0))
        honorLabel:setAnchorPoint(cc.p(0.5, 0.5))
        honorLabel:setColor(cc.c3b(246, 232, 155))
        layer:addChild(honorLabel)
        local honorLabelSize = honorLabel:getContentSize()
        local allWidthHalf = (honorLabelSize.width + 47)/2
        honorLabel:setPosition(ccp(320+(allWidthHalf-honorLabelSize.width/2), nameY-50))

        
        local rongyaoIcon = CCLoadSprite:createSprite("SC_IC_icon_rongyuzhi.png")
        rongyaoIcon:setAnchorPoint(cc.p(0.5, 0.5))
        rongyaoIcon:setScale(0.5)
        layer:addChild(rongyaoIcon)
        rongyaoIcon:setPosition(ccp(320-(allWidthHalf-honorLabelSize.width/2)-23, nameY-50))

        self.kaixiangziIcon = iconSpr
        self.kaixiangziName = nameLabel
        self.kaixiangziHonor = honorLabel
        self.kaixiangziRongyaoIcon = rongyaoIcon
    end))

    animationObj:runAction(utils.getDelayAction(4, function (  )
        animationObj:removeFromParent()
        self.kaixiangziIcon:removeFromParent()
        self.kaixiangziName:removeFromParent()
        self.kaixiangziHonor:removeFromParent()
        self.kaixiangziRongyaoIcon:removeFromParent()

        self:showFTChestUseView(Ornaments, overMaxStr)
    end))

    return true
end

function SkyCityBagBoxAnim:showFTChestUseView(Ornaments, overMaxStr)
    self:call("closeSelf")
    local FTChestUseView = Drequire('game.formationTrain.common.FTChestUseView')
    local view = nil
    if not string.isNilOrEmpty(overMaxStr) then
        local limit = self.ctl:getDecorationStackMaxNum()
        local contentStr = getLang("52691729", overMaxStr, limit)
        local function callback( )
            YesNoDialogExp(getLang("52691735"), contentStr, nil, {oneBtnOK = true})
        end
        view = FTChestUseView:create(Ornaments, 7, callback)
    else
        view = FTChestUseView:create(Ornaments, 7)
    end
    PopupViewController:addPopupView(view)
end

return SkyCityBagBoxAnim