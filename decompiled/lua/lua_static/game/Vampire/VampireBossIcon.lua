local VampireBossIcon = class("VampireBossIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function VampireBossIcon.create(nodeSize, contentSize)
    -- dump("VampireBossIcon.create-----------")
    if require("game.Vampire.VampireBossController").getInstance():checkBeOpen() == false then
        return false
    end

    local view = VampireBossIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then --设置view的尺寸属性
        return view
    end

    return false
end

function VampireBossIcon:initView(nodeSize, contentSize) --view初始化函数
    -- dump("VampireBossIcon.initView-----------")
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width * 0.5, nodeSize.height * 0.5)
    bg:setScale(0.8)
    self:addChild(bg)
    CCLoadSprite:call("loadDynamicResourceByName", "VampireBoss_face")
    local sprBg = getSafeSprite("vampireboss_icon.png", "dragonBattleBtn.png")
    if sprBg then
        sprBg:setPosition(cc.p(nodeSize.width * 0.5, nodeSize.height * 0.5))
        sprBg:setScale(0.8)
        self:addChild(sprBg)
    end
    
    self.label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
    if self.label then
        self.label:setColor(cc.c3b(255, 255, 255))
        self.label:setPosition(cc.p(nodeSize.width * 0.5, 5))
        self:addChild(self.label)
        
        local obj = ActivityController.getInstance():call("getActObj", "57679")
        if obj then
            local et = obj:getProperty("endTime") or 0xffffffff
            local now = GlobalData:call("getWorldTime")
            utils.attachCDForLabel( self.label, et,nil,nil,nil, nil)
        end
    end
    self:setVisible(false)
    -- self:checkVisible()
    require("game.Vampire.VampireBossController").getInstance():reqSeverBossInfo()

    return true
end

function VampireBossIcon:onCleanup()
    -- dump(" VampireBossIcon:onCleanup ~~~~")
end

function VampireBossIcon:checkVisible()
end

function VampireBossIcon:updateEvent()
end

function VampireBossIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    if sceneId == SCENE_ID_WORLD then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

function VampireBossIcon:touchEvent()
    -- self.ctl:openActivityView()
    local ctrl = require("game.Vampire.VampireBossController").getInstance()
    local data = ctrl:getBossInfoData()
    if table.isNilOrEmpty(data) then
		return
	end

    local function showView()
        local view = Drequire("game.Vampire.VampireMainView"):create()
        PopupViewController:addPopupInView(view)
    end

    if data.stateType < 3 then
        local pointId = tonumber(data.pointId) or 0
        local point = WorldController:call("getPointByIndex", tonumber(pointId))
        WorldMapView:call("gotoTilePoint", point)
        WorldMapView:call("instance"):call("gotoTilePoint", point, false, -1, -1, 0.5)
        runTimeDelayFunc(self, showView, 0.5)
    else
        showView()
    end
end


return VampireBossIcon
