-- 家园系统内城ui
local SkyInnerCityUiNode = class("SkyInnerCityUiNode", cc.Layer)
local SkyCityBagController = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
local SkyCityScienceController = require("game.SkyCity.Science.SkyCityScienceController").getInstance()
local SkyCityTradeController = require("game.SkyCity.Trade.SkyCityTradeController").getInstance()
local SkyCityOrnamentController = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
local SkyInnerCityCtrl = require("game.SkyCity.InnerCity.SkyInnerCityCtrl").getInstance()

function SkyInnerCityUiNode:create()
    CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_1_face")
    local node = SkyInnerCityUiNode.new()
    Drequire("game.SkyCity.InnerCity.SkyInnerCityUiNode_ui"):create(node, 0)
    node:initNode()
    return node
end


function SkyInnerCityUiNode:initNode()
    LuaScriptGuideController:getInstance():addUI("SkyHome_INF_Bag", self.ui.m_btnBag)
    LuaScriptGuideController:getInstance():addUI("SkyHome_INF_Skill", self.ui.m_btnTech)
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setAnchorPoint(ccp(0, 1))
    self.originNum = 0
    self:ignoreAnchorPointForPosition(false)
    self:setPositionY(self.winSize.height)
    -- dump("gaodu::"..self.winSize.height)
    if getIsLowView() then
        -- dump("1gaodu::"..self.winSize.height)
        self.ui.m_nodeDown:setPositionY(280) --self.winSize.height) 
    else
        self.ui.m_nodeDown:setPositionY(50)--self.winSize.height)
    end
	self:setView()

    if CCCommonUtilsForLua:isIosAndroidPad() then self:setScale(2.4) end
end

function SkyInnerCityUiNode:setView()
    self.ui.m_nodeTech:setVisible(not SkyCityOrnamentController:isOthersInnerCity())
    self.ui.m_nodeBag:setVisible(not SkyCityOrnamentController:isOthersInnerCity())
    self.ui.m_bgTech:setVisible(not SkyCityOrnamentController:isOthersInnerCity())
    self.ui.m_bgBag:setVisible(not SkyCityOrnamentController:isOthersInnerCity())
	
	self.ui.m_lblFun1:setString(getLang("52630005"))
	self.ui.m_lblFun2:setString(getLang("105532"))
    self.ui.m_lblFun3:setString(getLang("52691703"))
    local tradeOpenState = CCCommonUtilsForLua:isFunOpenByKey("sky_city_transaction")
    if tradeOpenState then
        self.ui.m_nodeBag:setPositionX(160)
        self.ui.m_nodeTech:setPositionX(320)
    end
    self.ui.m_nodeTrade:setVisible(not SkyCityOrnamentController:isOthersInnerCity() and tradeOpenState)
end

function SkyInnerCityUiNode:updateData(tbl)
    local data = SkyCityOrnamentController:isOthersInnerCity() and atoi(SkyCityOrnamentController.othersSkyCityHonor) or SkyCityEntranceController:getPlayerInfo().skyCityHonor
    local addNum = data - self.originNum
    if not table.isNilOrEmpty(tbl) 
    and not (tbl.placeIndex == nil and tbl.retractIndex == nil ) then

       if addNum ~= 0 then
            local opIndex = tbl.placeIndex or tbl.retractIndex
            local tile = SkyInnerCityCtrl.tileTbl[opIndex] or nil 
            local pos = cc.p(0, 0)
            if tile ~= nil then
                local _targetPos2 = tile.parentNode:convertToWorldSpace(tile.pos);
                local newPos = self.ui.m_nodeTxtAni:convertToNodeSpace(_targetPos2)
                pos = cc.p(newPos.x, newPos.y)
            end
            self:createTxtFlyAni(addNum, data, pos)
       end
    else
        self.ui.m_lblPoint:setString(CC_CMDITOA(data))
    end
    self.originNum = data
end

function SkyInnerCityUiNode:onBtnClickTech()
    gNotifierCenter:trigger("MsgSkyInnerCityTileBtnsClose")
    gNotifierCenter:trigger("SkyInnerCityView:setInnerCityMode", 1)
	SkyCityScienceController:openScienceView()
end

function SkyInnerCityUiNode:onBtnClickBag()
    gNotifierCenter:trigger("MsgSkyInnerCityTileBtnsClose")
    gNotifierCenter:trigger("SkyInnerCityView:setInnerCityMode", 1)
    local callback = function(data)
        local tbl = {
            beginMoveIndex = 1,
            mode = 3,
            placeData = data,
        }
        gNotifierCenter:trigger("SkyInnerCityView:beginMove", tbl)
    end
    SkyCityBagController:openBagView(1, callback)
end

function SkyInnerCityUiNode:onBtnClickTrade()
    gNotifierCenter:trigger("MsgSkyInnerCityTileBtnsClose")
    gNotifierCenter:trigger("SkyInnerCityView:setInnerCityMode", 1)
	SkyCityTradeController:openTradeView()
end

function SkyInnerCityUiNode:onReturnButtonClick()
	PopupViewController:call("removeLastPopupView")
    if not SkyCityOrnamentController:isOthersInnerCity() then 
        local view = Drequire("game.TheHeavens.TheHeavensMainView"):create()
        PopupViewController:addPopupInView(view)
    end
end

function SkyInnerCityUiNode:onClickFAQ()
	FaqHelper:call("showSingleFAQ", "45338")
end

function SkyInnerCityUiNode:onEnter()
    gNotifierCenter:listen("SkyInnerCityView:updateData", self.updateData, self)  
    self:updateData()
end

function SkyInnerCityUiNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

function SkyInnerCityUiNode:createTxtFlyAni(num, finalNum, startPos)
    local dy = cc.DelayTime:create(0.5)
    local numNode = self:createNumNode(num)
    numNode:setVisible(false)
    numNode:setPosition(startPos)
    self.ui.m_nodeTxtAni:addChild(numNode)

    local scaleTo = cc.ScaleTo:create(0.5, 1.2)
    local cb1 = function ()
        numNode:setVisible(true)
    end
    local cf1 = cc.CallFunc:create(cb1)
    local cb2 = function ()
        self.ui.m_lblPoint:setString(CC_CMDITOA(finalNum))
        numNode:removeFromParent()
    end
    local cf2 = cc.CallFunc:create(cb2)

    local _targetPos = cc.p(self.ui.m_nodeRongyu:getPosition())
    local _targetPos2 = self.ui.m_nodeRongyu:getParent():convertToWorldSpace(_targetPos);
    local _targetPos3 = self.ui.m_nodeTxtAni:convertToNodeSpace(_targetPos2)
    local moveTo = cc.MoveTo:create(0.7, _targetPos3)

    local seq = {dy, cf1, scaleTo, moveTo, cf2}
    numNode:runAction(cc.Sequence:create(unpack(seq)))
end

function SkyInnerCityUiNode:createNumNode(num)
    local node = cc.Node:create()
    local sprBg = utils.getSafeSprite("SC_IC_rongyidi.png", "blankFrame.png")
    -- node:addChild(sprBg)
    local sprIcon = utils.getSafeSprite("SC_IC_icon_rongyuzhi.png", "blankFrame.png")
    sprIcon:setScale(0.5)
    node:addChild(sprIcon)
    local numTbl = {}
    local fig = num > 0 and "add" or "minis"
    local numPic = num > 0 and "pve_blue_num_" or "PVE_blood_"
    num = math.abs(num)
    while num > 0 do
        local perNum = num % 10
        num = math.floor(num / 10)
        table.insert(numTbl, tostring(perNum))
    end
    table.insert(numTbl, fig)

    for k=#numTbl, 1, -1 do
        local picName = string.format("%s%s.png", numPic, numTbl[k])
        local spr = utils.getSafeSprite(picName, picName)
        spr:setScale(0.5)
        spr:setPositionX(((#numTbl+1)/2-k)*20)
        node:addChild(spr)
    end
    sprIcon:setPositionX(-(#numTbl+1)*20/2-15)
    node:setScale(0.8)
    return node
end

function SkyInnerCityUiNode:checkScienceHasUpdate()
    local ctl = require("game.SkyCity.Science.SkyCityScienceController").getInstance()
    local function callback(rel)
        self.ui.m_scienceRedPoint:setVisible(rel)
    end

    ctl:reqCanUpdate(callback)
end

return SkyInnerCityUiNode