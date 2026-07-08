local TacticalDepLvUpCell = class("TacticalDepLvUpCell",function ( )
    return CCTableViewCell:create()
end)

function TacticalDepLvUpCell:create()
    local cell = TacticalDepLvUpCell.new()
    Drequire("game.TacticalDeploy.TacticalDepLvUpCell_ui"):create(cell)
    if cell:init() then
        return cell
    end
end

function TacticalDepLvUpCell:init()
    self.ctl = TacticalDepController.getInstance()
    return true
end

function TacticalDepLvUpCell:refreshCell(info, idx)
    if idx%2 == 0 then
        self.ui.m_cellBG:setVisible(true)
    else
        self.ui.m_cellBG:setVisible(false)
    end
    self.ui.m_sprNode:removeAllChildren()
    self.ui.m_NOSpr:setVisible(false)
    self.ui.m_OKSpr:setVisible(true)
    self.ui.m_getBtn:setVisible(false)
    self.ui.m_name:setString("")


    self.type = 0 -- 0:资源 1:goods 2:前置条件 3:城堡等级限制 4:其他阵法球正在升级
    self.needItem = info.itemId
    self.cost = tonumber(info.cost) or 0
    self.type = info.type or 0
    if self.type < 4 then
        self.needItem = tonumber(self.needItem)
    end
    self.parent = info.parent
    self.isEnough = false
    local iconName = ""
    local pic = nil
    local name = ""
    local currentNum = 0
    -- dump(self.needItem,"hxq self.needItem is ")
    --资源
    if self.type == 0 then
        iconName = CCCommonUtilsForLua:call("getResourceIconByType",self.needItem)        
        name = CCCommonUtilsForLua:call("getResourceNameByType",self.needItem)
        if self.needItem < 5 then       
            currentNum = CCCommonUtilsForLua:call("getCurResourceByType",self.needItem)
        elseif self.needItem == 5 then       
            currentNum = GlobalDataCtr.getPlayerGold()
        end
        pic = CCLoadSprite:createSprite(iconName)
        if currentNum >= self.cost then
            self.isEnough = true
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("102153"))--获取更多
    --道具
    elseif self.type == 1 then        
        local tinfo = ToolController:call("getToolInfoByIdForLua", self.needItem)
        if tinfo then
            iconName = tinfo:getProperty("icon")..".png"
            currentNum = tinfo:call("getCNT")
            name = tinfo:call("getName")
        end
        pic = CCLoadSprite:createSprite(iconName)
        if currentNum >= self.cost then
            self.isEnough = true
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("102153"))--获取更多
    --前置条件
    elseif self.type == 2 then
        local id = CCCommonUtilsForLua:getPropByIdGroup("Aormation_Arms_Effect", tostring(self.needItem), "Aormation_id")
        local armyType = tonumber(CCCommonUtilsForLua:getPropByIdGroup("Aormation_Arms_Effect", tostring(self.needItem), "arms"))
        local level = tonumber(CCCommonUtilsForLua:getPropByIdGroup("Aormation_Arms_Effect", tostring(self.needItem), "level"))
        self.pre_key = id.."_"..tostring(armyType).."_"..tostring(level)
        local Info = self.ctl.TacticalActData[id].propInfo
        local currentLevel = Info[armyType].level
        if level <= currentLevel then
            self.isEnough = true
        end
        name = getLang(CCCommonUtilsForLua:getPropByIdGroup("Aormation_Arms_Effect", tostring(self.needItem), "arms_name")).."Lv."..level
        
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("115018")) --查看
    --城堡等级
    elseif self.type == 3 then
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if self.cost <= mainCityLv then
            self.isEnough = true
        end
        name = getLang("180039",self.cost)
    --其他阵法球正在升级    
    elseif self.type == 4 then
        self.isEnough = false
        local armName = self.ctl.TacticalPropInfo[self.needItem].arms_name
        name = getLang(armName)..":"..getLang("164075")--正在升级
        self.pre_key = self.needItem
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("115018")) --查看
    end
    self.ui.m_name:setString(name)

    --添加图标
    if iconName ~= "" and nil ~= pic then
        CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 50, true) 
        self.ui.m_sprNode:addChild(pic)
    end

    local label = CCLabelIF:call("create","")
    if self.type == 0 or self.type == 1 then
        local txt = tostring(currentNum).."/"..self.cost       
        label:call("setString",txt)
        label:call("setFontSize",18)
    else
        self.ui.m_name:setPositionX(20)
    end

    if self.isEnough then
        self.ui.m_OKSpr:setVisible(true)
        self.ui.m_NOSpr:setVisible(false)
        label:setColor(cc.c3b(4,150,8))        
    else
        if self.type ~= 3 then
            self.ui.m_getBtn:setVisible(true)
        end
        self.ui.m_NOSpr:setVisible(true)
        self.ui.m_OKSpr:setVisible(false)
        label:setColor(cc.c3b(255,237,220))
        self.parent.lock = true
    end
    self.ui.m_rootNode:removeChildByTag(25)
    local wid = self.ui.m_name:getContentSize().width
    label:setPosition(ccp(80+wid,25))
    label:setAnchorPoint(ccp(0,0.5))
    label:setTag(25)
    self.ui.m_rootNode:addChild(label)      
end

function TacticalDepLvUpCell:onClickGet()
    if self.type == 0 then
        if self.needItem < 5 then
            local view = Drequire("game.CommonPopup.UseResToolView"):create(self.needItem)
            if view then
                CCSafeNotificationCenter:postNotification("TacticalDepLvUpView.closeView")
                PopupViewController:addPopupInView(view)
            end
        elseif self.needItem == 5 then
            YesNoDialog:call("gotoPayTips")
            return
        end
    elseif self.type == 1 then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.needItem))
        if view then
            PopupViewController:call("addPopupView", view)
        end
    elseif self.type == 2  and self.pre_key then
        local view = Drequire("game.TacticalDeploy.TacticalDepLvUpView"):create(self.pre_key)
        if view then
            PopupViewController:call("addPopupView", view)
        end
    elseif self.type == 4 then
        local view = Drequire("game.TacticalDeploy.TacticalDepLvUpView"):create(self.pre_key,1)
        if view then
            PopupViewController:call("addPopupView", view)
        end
    end
end

function TacticalDepLvUpCell:onEnter( )
    registerScriptObserver(self,self.showParticle,"TacticalDepLvUpCell.showParticle")
end

function TacticalDepLvUpCell:onExit( )
    unregisterScriptObserver(self,"TacticalDepLvUpCell.showParticle")
end

function TacticalDepLvUpCell:showParticle( )
    self.ui.m_particleNode:removeAllChildren()
    local params = {}
    params.parNode = self.ui.m_particleNode
    params.isClearBeforeAdd = true
    params.tblParticles = {"sp_Extraction_4"}
    params.tblPositions= {cc.p(0,0)}
    createParticles(params)
end

return TacticalDepLvUpCell
