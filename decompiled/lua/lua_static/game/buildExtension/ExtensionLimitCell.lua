local ExtensionLimitCell = class("ExtensionLimitCell",function ( )
    return CCTableViewCell:create()
end)

function ExtensionLimitCell:create()
    local cell = ExtensionLimitCell.new()
    Drequire("game.buildExtension.ExtensionLimitCell_ui"):create(cell)
    return cell
end

function ExtensionLimitCell:init()
    self.ctl = TacticalDepController.getInstance()
    return true
end

function ExtensionLimitCell:refreshCell(info, idx)
    -- if idx%2 == 0 then
    --     self.ui.m_cellBG:setVisible(true)
    -- else
    --     self.ui.m_cellBG:setVisible(false)
    -- end
    self.ui.m_sprNode:removeAllChildren()
    self.ui.m_NOSpr:setVisible(false)
    self.ui.m_OKSpr:setVisible(true)
    self.ui.m_getBtn:setVisible(false)
    self.ui.m_name:setString("")


    self.type = 0 -- 0:资源 1:goods 2:前置条件 3:其他部件正在升级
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
        name = ""--CCCommonUtilsForLua:call("getResourceNameByType",self.needItem)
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
        local condiction = info.level_condiction
        name = getLang(info.name)..":"..getLang("102272",info.level)
        iconName = info.pic
        pic = CCLoadSprite:createSprite(iconName)
        dump(info,"hxq info is ")     
        if condiction then
            self.isEnough = true
        else
            self.isEnough = false
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("115018")) --查看
        end
    --其他部位正在升级    
    elseif self.type == 3 then
        self.isEnough = false
        --TODO

        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("115018")) --查看
    end
    self.ui.m_name:setString(name)

    --添加图标
    if iconName ~= "" and nil ~= pic then
        CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 35, true) 
        self.ui.m_sprNode:addChild(pic)
    end

    local label = CCLabelIF:call("create","")
    if self.type == 0 or self.type == 1 then
        local txt = CC_CMDITOA(self.cost)       
        label:call("setString",txt)
        label:call("setFontSize",18)
    end

    self.ui.m_rootNode:removeChildByTag(25)
    local wid = string.isNilOrEmpty(name) and 0 or self.ui.m_name:getContentSize().width
    local offset_x = self.type == 0 and 90 or 100
    label:setPosition(ccp(offset_x+wid,25))
    label:setAnchorPoint(ccp(0,0.5))
    label:setTag(25)
    local label_wid = label:call("getContentSize").width
    if label_wid > 200 then
        self.ui.m_adjustNode:setPositionX(label_wid - 200)
    end
    self.ui.m_rootNode:addChild(label)  
    if self.realLabel then
        setLabelReduce(self.realLabel, 0)
        self.realLabel:removeFromParent()
        self.realLabel = nil
    end
    --英雄扩建作用号
    if info.effect   then
      
        --道具中黑金石
        if self.type == 1 and self.needItem ~= 36000116 then
            return
        end
        local fix = CCCommonUtilsForLua:call("getEffectValueByNum", tonumber(info.effect.fix))
        local rate = CCCommonUtilsForLua:call("getEffectValueByNum", tonumber(info.effect.rate))/100
        local fixNext = CCCommonUtilsForLua:call("getEffectValueByNum", tonumber(info.effect.fixNext))
        local rateNext = CCCommonUtilsForLua:call("getEffectValueByNum", tonumber(info.effect.rateNext))/100
       
        --Dprint("fix,rate,fixNext,rateNext",fix,rate,fixNext,rateNext)
        label:call("setString",CC_ITOA_K(math.floor(currentNum)).."/")
      
        local value = math.max(self.cost/(1 + rate + rateNext) - fix - fixNext,0)
        value = math.floor(value)
       
      
        local realLabel = cc.Label:createWithSystemFont(CC_ITOA_K(self.cost), "Helvetica", 18, cc.size(0.0,0))
        realLabel:setColor(cc.c3b(222,222,222))
        realLabel:setAnchorPoint(ccp(0,0.5))
        self.ui.m_rootNode:addChild(realLabel)  
        realLabel:setPosition(ccp(label:getPositionX()+label:call("getContentSize").width +5,25))
       
        if value < self.cost then
            setLabelReduce(realLabel, 2, CC_CMDITOA(value), true)
        end
        self.realLabel = realLabel
        self.isEnough = currentNum >= value
      
    end

    if self.isEnough then
        self.ui.m_OKSpr:setVisible(true)
        self.ui.m_NOSpr:setVisible(false)
        label:setColor(cc.c3b(222,222,222))
    else
        if self.type ~= 3 then
            self.ui.m_getBtn:setVisible(true)
        end
        self.ui.m_NOSpr:setVisible(true)
        self.ui.m_OKSpr:setVisible(false)
        label:setColor(cc.c3b(255,237,220))
        self.parent.lock = true
    end
end

function ExtensionLimitCell:onClickGet()
    --资源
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
    --道具
    elseif self.type == 1 then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.needItem))
        if view then
            PopupViewController:call("addPopupView", view)
        end
    elseif self.type == 2 then
        PopupViewController:call("removeLastPopupView")        
        local callback = function()
            self:openBuildUpgradeView()
            if self.m_entryId then
                local scheduler = cc.Director:getInstance():getScheduler()
                scheduler:unscheduleScriptEntry(self.m_entryId)              
                self.m_entryId = nil
            end
        end
        --加个延迟,把镜头的缩放拉到之前水平
        local scheduler = cc.Director:getInstance():getScheduler()       
        self.m_entryId = scheduler:scheduleScriptFunc(function() callback() end, 0.3, false)        
    end
end

-- 打开建筑升级
function ExtensionLimitCell:openBuildUpgradeView()
    if CCCommonUtilsForLua:isFunOpenByKey("building_opt_upgrade") then
        local params = {buildId=self.needItem, cityType=CityType.CityMain, pos=0}
        local view = Drequire("game.building.BuildUpgradeViewLua"):create(params)
        PopupViewController:addPopupInView(view)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("BuildUpgradeView"), "name")
        dict:setObject(CCString:create(tostring(self.needItem)), "buildId")
        dict:setObject(CCString:create(tostring(CityType.CityMain)), "cityType")
        dict:setObject(CCString:create("0"), "pos")
        LuaController:call("openPopViewInLua", dict)
    end
end

function ExtensionLimitCell:onEnter( )
    registerScriptObserver(self,self.showParticle,"ExtensionLimitCell.showParticle")
end

function ExtensionLimitCell:onExit( )
    unregisterScriptObserver(self,"ExtensionLimitCell.showParticle")
end

function ExtensionLimitCell:showParticle( )
    self.ui.m_particleNode:removeAllChildren()
    local params = {}
    params.parNode = self.ui.m_particleNode
    params.isClearBeforeAdd = true
    params.tblParticles = {"sp_Extraction_4"}
    params.tblPositions= {cc.p(0,0)}
    createParticles(params)
end

return ExtensionLimitCell
