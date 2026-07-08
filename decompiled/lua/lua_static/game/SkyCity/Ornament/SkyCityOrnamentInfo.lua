
local SkyCityOrnamentInfo = class("SkyCityOrnamentInfo", 
function()
    return PopupBaseView:create()
end
)

function SkyCityOrnamentInfo:create(data, isSelf)
    local view = SkyCityOrnamentInfo.new()
    if isSelf then 
        Drequire("game.SkyCity.Ornament.SkyCityOrnamentInfo_ui"):create(view, 0)
    else
        Drequire("game.SkyCity.Ornament.SkyCityOrnamentInfoNotSelf_ui"):create(view, 0)
    end
	if view:initView(data, isSelf) == false then
		return nil
	end
  	return view
end

function SkyCityOrnamentInfo:initView(data, isSelf)
    self.ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    self.isSelf = isSelf
    self.data = data
    self.ui.m_title:setString(getLang(data.config.name))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_updateBtn, getLang("672497"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_decomposeBtn, getLang("9200691"))

    local icon = CCLoadSprite:createSprite(data.config.img .. ".png")
    self.ui.m_iconNode:addChild(icon)

    local infoIconSize = data.config.infoiconsize
    if infoIconSize ~= nil then 
        local infoIconSizes = string.split(infoIconSize, ";")
        icon:setScale(infoIconSizes[1])
        icon:setPositionX(infoIconSizes[2])
        icon:setPositionY(infoIconSizes[3])
    end
    
    self.ui.m_qualityLabel:setColor(self.ctl:getOrnamentColorByQuality(data.config.quality))
    self.ui.m_qualityLabel:setString(getLang(self.ctl:getOrnamentNameByQuality(data.config.quality)))
    self.ui.m_desLabel:setString(getLang(data.config.description))
    self.ui.m_sourceLabel:setString(getLang(data.config.source_des))
    -- if data.sourceType == 0 then --未知来源
    --     self.ui.m_sourceLabel:setVisible(false)
    -- end

    -- if data.sourceType == 1 then --商城购买
    --     self.ui.m_sourceLabel:setString(getLang("672492", getLang("672493")))
    -- end

    -- if data.sourceType == 2 then --开箱
    --     local bagCtl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
    --     local itemConfig = bagCtl:findConfigById(data.sourceId)
    --     if itemConfig then 
    --         self.ui.m_sourceLabel:setString(getLang("672492", getLang(itemConfig.name)))
    --     end
    -- end
    
    self.ui.m_qualityLabelD:setString(getLang("672585"))
    self.ui.m_desLabelD:setString(getLang("672586"))
    self.ui.m_sourceLabelD:setString(getLang("672587"))
     
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)

    if not isSelf then 
        return
    end

  

    self.ui.m_decomposeBtn:setVisible( data.config.decompose == "1" )
    self:updateData(self.data)
    
    self:initCResponseHandler()
    
    return true
end

function SkyCityOrnamentInfo:updateData(data)
    self.ui.m_curHonorLabel:setString(getLang("52679972", CC_CMDITOA(atoi(self.ctl:findLevelConfigByLevel(data.level)))))
    self.ui.m_curLevelLabel:setString("Lv." .. data.level)
    
    if data.landIndex ~= nil and data.landIndex > 0 then 
        self.ui.m_decomposeBtn:setEnabled(false)
    end

    local nextLevel = data.level+1
  
    if nextLevel >  tonumber(data.config.max_level) then
        self.ui.m_maxHonorLabel:setString(getLang("52679972", CC_CMDITOA(atoi(self.ctl:findLevelConfigByLevel(data.level)))))
        self.ui.m_maxLevelLabel:setString("Lv.MAX")
        self.ui.m_nextLevelLabel:setColor(cc.c3b(241, 232, 6))
        self.ui.m_updateBtn:setEnabled(false)
        self.ui.m_buyIcon:setVisible(false)
        self.ui.m_curNode:setVisible(false)
        self.ui.m_nextNode:setVisible(false)
        self.ui.m_maxNode:setVisible(true)
    else 
        local nextHonor = self.ctl:findLevelConfigByLevel(nextLevel)

        self.ui.m_nextHonorLabel:setString(getLang("52679972", CC_CMDITOA(nextHonor)))
        self.ui.m_nextLevelLabel:setString("Lv." .. nextLevel)
        self.ui.m_buyIcon:setVisible(true)

        local config = self.ctl:findLevelConfigDataByLevel(nextLevel)
        if config == nil then return end
        local strs = string.split(config.up_consume, ";")

        local id = strs[1]
        local num = strs[2]
        self.useItemId = id
        --道具数量
	    local toolInfo = ToolController:call("getToolInfoForLua",tonumber(id))
	    local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
	    self.ui.keyNumber:setColor(cnt < tonumber(num) and cc.c3b(222,25,25) or cc.c3b(255,255,255))
	    self.ui.keyNumber:setString(CC_ITOA_2K(cnt).."/"..CC_CMDITOA(num))

        --道具图标
	    local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(id), "icon")..".png"
	    frame = CCLoadSprite:call('getSF', iconStr)
	    if frame then
	    	self.ui.keySprite:setSpriteFrame(frame)		
	    end
	    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.keySprite, 45, true)

    end
end

---增加道具
function SkyCityOrnamentInfo:onClickAddBtn()
	if self.useItemId then		
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		PopupViewController:call("addPopupView", ItemGetMethodView:create(self.useItemId))
	end
end

function SkyCityOrnamentInfo:onUpdateClick()
    if not self.ui.m_updateBtn:isEnabled() then
        self.ui.m_updateBtn:setEnabled(false)
        return
    end
    if CCCommonUtilsForLua:isFunOpenByKey("decoration_stack") then
        local limit = self.ctl:getDecorationStackMaxNum()
        local nextLvCount = self.ctl:getOrnamentCount(self.data.uuid)
        if nextLvCount and nextLvCount>=limit then
            local nextLv = self.data.level+1
            local contentStr = getLang("52691730", getLang('52691731',nextLv,getLang(self.data.config.name)), limit)
            CCCommonUtilsForLua:call("flyHint","","",contentStr)
            return false
        end
    end
    local function callback(tbl)
        local newUuid = self.data.uuid
        if tbl.newDecoration then
            newUuid = tbl.newDecoration.uuid
        end
        local newdata = self.ctl:findOrnamentDataByUUID(newUuid)
        if newdata ~= nil then 
            self.data = newdata
            self:updateData(self.data)
            gNotifierCenter:trigger("SkyCityUpdateAllData")

            if self.m_cresponseNode then
                self.m_cresponseNode:onResponse({
                    self.ui.m_nextLevelLabel
                }, true)
            end
        end
    end
    self.ctl:reqUpdate(self.data.uuid, callback)
    return true
end

function SkyCityOrnamentInfo:onCloseClick()
    local opt = {
        isLevelUp = true,
        placeIndex = self.data.landIndex,
        retractIndex = nil,
    }
    gNotifierCenter:trigger("SkyInnerCityView:updateData", opt)
    self:call("closeSelf")
end

function SkyCityOrnamentInfo:decomposeOrnament(data, num)
    local function callback( )
        --确认分解
        local function succCallback(tbl)
            self:call("closeSelf")
            gNotifierCenter:trigger("SkyCityUpdateAllData")
        end
        self.ctl:reqDecompose(data.uuid, num, succCallback)
    end

    local view = Drequire("game.SkyCity.Ornament.SkyCityOrnamentDecomposeView"):create(data, callback)
    PopupViewController:addPopupView(view)
end

function SkyCityOrnamentInfo:onDecomposeClick()
    if CCCommonUtilsForLua:isFunOpenByKey("decoration_stack") then
        local view = Drequire("game.SkyCity.Ornament.SkyCityOrnamentNumConfirm"):create(self.data)
        PopupViewController:addPopupView(view)
        return
    end

    self:decomposeOrnament(self.data, 1)
end

function SkyCityOrnamentInfo:onLevelInfoClick()
    local view = Drequire("game.SkyCity.Ornament.SkyCityOrnamentLevelInfo"):create(self.data.config.id, self.data)
    PopupViewController:addPopupView(view)
end

function SkyCityOrnamentInfo:onOrnamentNumConfirmClick(itemData, itemid, num)
    itemData.decomposeNum = num
    self:decomposeOrnament(itemData, num)
end

function SkyCityOrnamentInfo:onEnter()
    gNotifierCenter:listen("SCOrnamentNumConfirm", self.onOrnamentNumConfirmClick, self)
end

function SkyCityOrnamentInfo:onExit()
    gNotifierCenter:ignore("SCOrnamentNumConfirm", self.onOrnamentNumConfirmClick, self)
end

function SkyCityOrnamentInfo:onTouchBegan( x,y )
    if touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end
function SkyCityOrnamentInfo:onTouchMoved( x,y )
    
end
function SkyCityOrnamentInfo:onTouchEnded( x,y )
    if (not touchInside(self.ui.m_touchLayer, x, y)) and (not self.onTouch) then
        self:call("closeSelf")
    end
end

function SkyCityOrnamentInfo:initCResponseHandler()
    local params = {}
    params.moduleType = 2
    params.clickBtn = self.ui.m_updateBtn
    params.moduleType = 14
    params.requestFun = function()
        return self:onUpdateClick()
    end
    params.canRequest = function()
        return self.ui.m_updateBtn:isEnabled()
    end
    self.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode)
end

return SkyCityOrnamentInfo