require("game.allianceBoss.AllianceBossController")

local proTag = 99
local AllianceBossIcon = class("AllianceBossIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function AllianceBossIcon.create(nodeSize, contentSize)
    if isCrossServerNow() then
        --非本服，直接返回
        return false
    end
    CCLoadSprite:call("loadDynamicResourceByName", "alliance_boss")
    local view = AllianceBossIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function AllianceBossIcon:initView(nodeSize, contentSize)  --view初始化函数

    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --头像
    local iconStr = AllianceBossController.getInstance():getCurBossGroupIcon()
    if iconStr then
        self.m_icon = CCLoadSprite:createSprite(iconStr)
        self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 10)
        self.m_icon:setScale(0.7)
        self:addChild(self.m_icon)
        self.m_icon:setZOrder(-999)
    else
        AllianceBossController.getInstance():startGetGroupInfo()
    end

    --进度条
    self.m_proNode = cc.Node:create()
    local proBg = CCLoadSprite:createSprite("hp_bg_icon.png")
    proBg:setAnchorPoint(cc.p(0, 0.5))
    self.m_proNode:addChild(proBg)

    local proSpr = CCLoadSprite:createSprite("hp_icon.png")
    proSpr:setAnchorPoint(cc.p(0, 0.5))
    proSpr:setPosition(cc.p(24, 0))
    proSpr:setTag(proTag)
    self.m_proNode:addChild(proSpr)
    self.m_proNode:setPosition(cc.p(5, 0))
    self.m_proNode:setScaleX(0.3)
    self.m_proNode:setScaleY(0.5)

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)
    self:addChild(self.m_labelBg)

    --文字
    self.m_label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    self.m_label:setColor(cc.c3b(255, 255, 255))
    self.m_label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)

    self:addChild(self.m_proNode)
    self:addChild(bg)
    self:addChild(self.m_label)

    -- self:setVisible(false)
    self.m_maxCount = 20
    self.m_nowCount = 20
    self.m_secenId = SceneController:call("getCurrentSceneId") 
    self:updateEvent()

    return true
end

function AllianceBossIcon:onSceneChanged(secenId)
    self.m_secenId = secenId
end

function AllianceBossIcon:updateEvent()
    if self.m_secenId == SCENE_ID_WORLD and checkAllianceBossState() == 2 and AllianceBossController.getInstance():getCurBossHP() ~= 0 then
        if AllianceBossController.getInstance():getCurBossHP() < 0 then
            -- 未获取到联盟boss信息
            self:setVisible(true)
            self.m_label:setString("")
            self.m_proNode:setVisible(false)
            self.m_labelBg:setVisible(false)
            if not self.m_icon then
                local iconStr = AllianceBossController.getInstance():getCurBossGroupIcon()
                if iconStr then
                    self.m_icon = CCLoadSprite:createSprite(iconStr)
                    self.m_icon:setPosition(self:getContentSize().width*0.5, self:getContentSize().height*0.5 + 10)
                    self.m_icon:setScale(0.7)
                    self:addChild(self.m_icon)
                end
            end

        else
            self:setVisible(true)
            self.m_nowCount = self.m_nowCount + 1
            if self.m_nowCount >= self.m_maxCount then
                self.m_nowCount = 0 
                local nowScale = AllianceBossController.getInstance():getCurBossHP()
                --向下取整，同步地格上boss血量数据
                nowScale = math.floor(nowScale)
                self.m_label:setString(nowScale .. "%")
                self.m_proNode:setVisible(true)
                local tempProSpr = self.m_proNode:getChildByTag(proTag)
                tempProSpr:setScaleX(nowScale / 100)
                self.m_labelBg:setVisible(false)
            elseif self.m_nowCount >= self.m_maxCount / 2 then
                self.m_label:setString(AllianceBossController.getInstance():getCurBossEndTime())
                self.m_proNode:setVisible(false)
                self.m_labelBg:setVisible(true)
            end
            if not self.m_icon then
                local iconStr = AllianceBossController.getInstance():getCurBossGroupIcon()
                if iconStr then
                    self.m_icon = CCLoadSprite:createSprite(iconStr)
                    self.m_icon:setPosition(self:getContentSize().width*0.5, self:getContentSize().height*0.5 + 10)
                    self.m_icon:setScale(0.7)
                    self:addChild(self.m_icon)
                end
            end
        end
    else
        self:setVisible(false)
    end
    -- Dprint("cjy 1111111111111")
end

function AllianceBossIcon:touchEvent()    
    local point = AllianceBossController.getInstance():getAliveBossPosition()
    WorldMapView:call("gotoTilePoint", point)
    local cIndex =  WorldController:call("getIndexByPoint", point)
    WorldMapView:call("openTilePanel", cIndex)
end

return AllianceBossIcon
