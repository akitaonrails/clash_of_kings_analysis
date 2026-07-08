local FactionWeatureView = class('FactionWeatureView', function()
    return PopupBaseView:create()
end)

local ccud = cc.UserDefault:getInstance()

function FactionWeatureView:create(weatherId)
    CCLoadSprite:call("loadDynamicResourceByName", "clash_weature")
    CCLoadSprite:call("loadDynamicResourceByName", "clash_taluopai")
    CCLoadSprite:call("loadDynamicResourceByName", "clash_taluopai2")
    local view = FactionWeatureView.new()
    Drequire("game.NewWorld.FactionWeatureView_ui"):create(view, 0)
    if view:initView(weatherId) == false then
        return nil
    end
    return view
end

function FactionWeatureView:initView(id)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.weatureTurn = self.m_ctrl:getWeatherTurn()
    self.weatureId = id
    self.weatureData = nil
    self.closelock = true
    self:initTouchLayer()
    self:call("setModelLayerOpacity", 0)
    self:updateWeatureData()
    self:initSpineObj()
    return true
end
 
function FactionWeatureView:initSpineObj()
    local turn = ccud:getIntegerForKey("ShowWeather_Turn", 0)
    local cardH = self.ui.m_pCardFrame:getContentSize().height
    local cardY = self.ui.m_pNodeIcon:getPositionY()
    self.ui.m_pNodeInfo:setPositionY(cardY - cardH/2 + 45)
    if turn == tonumber(self.weatureTurn) then
        self:showDetail()
        self.closelock = false
    else
        self.ui.m_pCardFrame:setVisible(false)
        self.ui.m_weaturePic:setVisible(false)
        self.spine = nil
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local jsonFile = string.join("", rootPath, "sk_Weature.json")
        local atlasFile = string.join("", rootPath, "sk_Weature.atlas")
        if cc.FileUtils:getInstance():isFileExist(atlasFile) and cc.FileUtils:getInstance():isFileExist(jsonFile) then
            local spineObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
            if spineObj then
                self.spine = spineObj
                self.ui.m_pNodeIcon:addChild(spineObj)
                spineObj:setPositionY(10)
                spineObj:setAnimation(0, "animation", false)
                spineObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
            end
        end
    end
end

function FactionWeatureView:spineEventHandler(event)
    if  event ~= nil and event.type == "event" then
        if event.eventData.name == "kamian" then
            self:showDetail()
        elseif event.eventData.name == "spineOver" then
            self.closelock = false
        end
    end
end

function FactionWeatureView:showDetail()
    self.ui.m_pNodeInfo:setVisible(true)
    self.ui.m_weaturePic:setVisible(true)
end

function FactionWeatureView:initSkillInfoView(data)
    self.ui.m_desc1:setVisible(false)
    local size = self.ui.m_pTbNode:getContentSize() 
    if not string.isNilOrEmpty(data.para1) then
        local tempTbl = string.split(data.para1, '|')
        if #tempTbl<=3 then
            size = cc.size(size.width, #tempTbl*45)
            self.ui.m_pTbNode:setContentSize(size)
        end
    end

    self.m_tableView = CCTableView:create(size)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_pTbNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function FactionWeatureView:cellSizeForTable(tab, idx)
    return 360, 42
end

function FactionWeatureView:numberOfCellsInTableView(tab)
    local effectInfo = self.weatureData.para1
    local effectVec = string.split(effectInfo, '|')
    return #effectVec
end

function FactionWeatureView:tableCellAtIndex(tab, idx)    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.NewWorld.WeatureSkillInfoCell"):create()
    end
    cell:refreshCell(self.weatureData, idx)
    return cell
end

function FactionWeatureView:updateWeatureData()
    self.ui.m_pNodeInfo:setVisible(false)
    local tb = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_fortune")
    local data = nil
    for k, v in pairs(tb) do
        if v.id == self.weatureId then
            data = v
            self.weatureData = data
            break
        end
    end

    if data then
        self.ui.m_weatureName:setString(getLang(data.name))
        self.ui.m_title:setString(getLang(data.title))
        local showNameFrame = string.isNilOrEmpty(data.name)
        self.ui.m_namePic:setVisible(showNameFrame)
        self.ui.m_nameNode:setVisible(not showNameFrame)
        if showNameFrame then
            self.ui.m_namePic:setSpriteFrame(CCLoadSprite:call("loadResource", data.pic.."_0.png"))
        end
        self:updateWeatherPic(data)
       
        if data.type ~= "2" then
            self.ui.m_desc1:setVisible(true)
            local desc = getLang(data.des)
            if not string.isNilOrEmpty(data.para2) then
                local para2Tbl = string.split(data.para2, "|")
                desc = getLangWithTable(data.des, para2Tbl)
            end
            self.ui.m_desc1:setString(desc)
        else
            self.ui.m_desc1:setVisible(false)
            self:initSkillInfoView(data)
        end
    end
end

function FactionWeatureView:updateWeatherPic(data)
    if data.pic and data.pic ~= "" then
        self.ui.m_weaturePic:setSpriteFrame(CCLoadSprite:call("loadResource", data.pic..".png"))
    else
        self.ui.m_weaturePic:setSpriteFrame(CCLoadSprite:call("loadResource", "fenzheng_bg_kapai_baoshai.png"))
    end
end

function FactionWeatureView:onClickCloseBtn( ... )
    local turn = ccud:getIntegerForKey("ShowWeather_Turn", 0)
    if turn == tonumber(self.weatureTurn) then
        self:call("closeSelf")
    else
        self:closeAction()
    end
end

function FactionWeatureView:onEnter()
end 

function FactionWeatureView:onExit()
end

function FactionWeatureView:closeAction()
    self:saveFirstTurn()
    self.ui.m_pMaskLayer:setVisible(false)
    self.ui.m_pNodeInfo:setVisible(false)
    local scaleTo = cc.ScaleTo:create(0.5,0)
    local callFunc = cc.CallFunc:create(function ( ... )
                self:stopAllActions()
                self:call("closeSelf")
                gNotifierCenter:trigger("closeWeatureView")
    end) 
    local sequence = cc.Sequence:create(scaleTo,callFunc)
    self.ui.m_bgNode:runAction(sequence)
end 

function FactionWeatureView:saveFirstTurn()
    local lastTrun = ccud:getIntegerForKey("ShowWeather_Turn")
    if lastTrun ~= self.weatureTurn then
        ccud:setIntegerForKey("ShowWeather_Turn", self.weatureTurn)
        ccud:flush()
    end
end

function FactionWeatureView:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end

function FactionWeatureView:onTouchBegan(x, y)
    if touchInside(self.ui.m_pMaskLayer, x, y) then
        return true
    end
    return false
end

function FactionWeatureView:onTouchEnded(x, y)
    if touchInside(self.ui.m_pMaskLayer, x, y) then
        if not self.closelock then
            self:onClickCloseBtn()
        end
    end
end

return FactionWeatureView
