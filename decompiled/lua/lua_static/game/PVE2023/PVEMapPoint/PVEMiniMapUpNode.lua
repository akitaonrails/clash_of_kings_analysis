local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local TOP_OFFSET = 110
local PVEMiniMapUpNode = class("PVEMiniMapUpNode", cc.Layer)

local PVEMiniMapBuildCell = class("PVEMiniMapBuildCell",
	function() 
		return cc.Layer:create() 
	end
)
PVEMiniMapBuildCell.__index = PVEMiniMapBuildCell

function PVEMiniMapUpNode:create()
    local node = PVEMiniMapUpNode.new()
    Drequire("game.PVE2023.PVEMapPoint.PVEMiniMapUpNode_ui"):create(node, 0)
    node:initNode()
    return node
end


function PVEMiniMapUpNode:initNode()
    CCLoadSprite:call("loadDynamicResourceByName", "DragonMinimap")

    self.m_data = {}
    PVEMapCtl:getMiniMapData()
    local winSize = cc.Director:getInstance():getIFWinSize()
    self:setAnchorPoint(ccp(0, 1))
    self:ignoreAnchorPointForPosition(false)
    self:setPositionY(winSize.height)
	self:setExploerPer()

    if CCCommonUtilsForLua:isIosAndroidPad() then self:setScale(2.4) end
end

function PVEMiniMapUpNode:updateData()
    local tmpBuild = {}
    local buildList = PVEMapCtl:getMiniMapBuildData()
	local k1 = PVEMapCtl:getMiniMapBuildConfig().k1
	local bArr1 = string.split(k1,";")
    for k, v in pairs(buildList) do
        local config = PVEMapCtl:getPVEConfig():getCarrierConfig(v.configId)
		local typeStr = PVEMapCtl:getMiniBuildUseType(config.mini_type, bArr1)
		if typeStr then
			if not tmpBuild[typeStr] then
				tmpBuild[typeStr] = 1
			else
				tmpBuild[typeStr] = tmpBuild[typeStr] + 1
			end
		end
    end

	-- local k1 = PVEMapCtl:getMiniMapBuildConfig().k1
	local k2 = PVEMapCtl:getMiniMapBuildConfig().k2
	local k3 = PVEMapCtl:getMiniMapBuildConfig().k3
	local k4 = PVEMapCtl:getMiniMapBuildConfig().k4
	local k5 = PVEMapCtl:getMiniMapBuildConfig().k5 or 300
	local k6 = PVEMapCtl:getMiniMapBuildConfig().k6
	-- local bArr1 = string.split(k1,";")
	local bArr2 = string.split(k2,";")
	local bArr3 = string.split(k3,";")
	local bArr4 = string.split(k4,";")
	local bArr6 = string.split(k6,";")
	for k, v in ipairs(bArr1) do
		local type = bArr1[k]
		if string.find(v, ",") then
			local typeTbl = string.split(v, ",")
			type = typeTbl[1]
		end
		local num = tmpBuild[type] or 0

		local tmp = {
            pic=bArr2[k],
            num=num,
            type=type,
			title=bArr3[k],
			content=bArr4[k],
			total=bArr6[k] or 0,
        }
        table.insert(self.m_data,tmp)
	end

    local fogData = PVEMapCtl:getMiniMapFogData()
    local userList = PVEMapCtl:getMiniMapUserData()

    local fogLen = 0
    for k, v in ipairs(fogData) do
        fogLen = fogLen + atoi(v["end"]) - atoi(v.start) + 1
    end
    local process = string.format("%.2f%%", fogLen*100/(PVEMapConst.MAP_SIZE.width * PVEMapConst.MAP_SIZE.height))
    self.ui.m_lblMemNum:setString(sizen(userList) .. "/" .. k5)
    -- self.ui.m_lblProcess:setString(getLang("52630459", process))
	self.ui.m_lblProcess:setString(getLang("52630860"))
    self:createTableView()
end

function PVEMiniMapUpNode:setExploerPer()
    if not self.progressBar then
        self.progressBar = cc.ProgressTimer:create(CCLoadSprite:createSprite("PVE_ditushoujijindu.png"))
        self.progressBar:setType(kCCProgressTimerTypeRadial)
        self.progressBar:setPercentage(PVEDataCtl:getFogOpenPercent())
        self.progressBar:setScale(0.5)
        self.progressBar:setRotation(180)
        self.ui.m_nodeFogPer:addChild(self.progressBar)
        self.ui.m_lblFogPer:setString(PVEDataCtl:getFogOpenPercent() .. "%")
    else
        self.progressBar:setPercentage(PVEDataCtl:getFogOpenPercent())
        self.ui.m_lblFogPer:setString(PVEDataCtl:getFogOpenPercent() .. "%")
    end

    self:flyOpenPar()
end

function PVEMiniMapUpNode:flyOpenPar()
    self.ui.m_nodeFogAni2:removeAllChildren()
    local cb1 = function ()
        local par1 = ParticleController:call("createParticle", "VIPGlow_3")
        self.ui.m_nodeFogAni2:addChild(par1)
    end
    local cf1 = cc.CallFunc:create(cb1)

    local cb2 = function ()
        self.ui.m_nodeFogAni2:removeAllChildren()
    end
    local cf2 = cc.CallFunc:create(cb2)

    local delay = cc.DelayTime:create(2.0)

    local seq = {cf1, delay, cf2}
    self.ui.m_nodeFogAni2:runAction(cc.Sequence:create(unpack(seq)))
end

function PVEMiniMapUpNode:onReturnButtonClick()
	PopupViewController:call("removeLastPopupView")
end

function PVEMiniMapUpNode:onEnter()
    gNotifierCenter:listen("PVEMiniMapView:updateData", self.updateData, self) 
	gNotifierCenter:listen("PVEUpdateOpenFog", self.setExploerPer, self)   
end

function PVEMiniMapUpNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

function PVEMiniMapUpNode:createTableView()
	self.ui.m_listNode:removeAllChildren()
	local listSize = self.ui.m_listNode:getContentSize()
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_listNode:addChild(self.m_tableView)
	self.m_tableView:reloadData()

	-- local contentSize = self.m_tableView:getContentSize()
	-- if listSize.height >= contentSize.height then
	-- 	self.m_tableView:setTouchEnabled(false)
	-- else
	-- 	self.m_tableView:setTouchEnabled(true)
	-- end
end

function PVEMiniMapUpNode:gridAtIndex(tab, idx)
	if (idx >= #self.m_data) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_data[idx + 1]

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(idx, data) end
	else
	 	local node = PVEMiniMapBuildCell:create(idx, data)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		node.newParentNode = self.ui.m_listNode
		cell:addChild(node)
	end

	return cell
end

function PVEMiniMapUpNode:numberOfCellsInTableView(tab)
	local cellNum = #self.m_data
	return math.floor(cellNum /2 + (cellNum % 2 == 0 and 0 or 1))
end

function PVEMiniMapUpNode:numberOfGridsInCell(tab)
	return 2
end

function PVEMiniMapUpNode:gridSizeForTable(tab)
	return 188, 70
end

--PVEMiniMapBuildCell 
function PVEMiniMapBuildCell:create(idx, data)
	local node = PVEMiniMapBuildCell.new()
	if node:initNode(idx, data) then
		return node
	end
end

function PVEMiniMapBuildCell:initNode(idx, data)
	local ccbUri = "PVEMiniMapBuildCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(idx, data)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	return true
end

function PVEMiniMapBuildCell:setData(idx, data)
	self.data = data
	self.type = data.type
	local spr = CCLoadSprite:call("getSF", data.pic .. ".png")
	if spr then
		self.m_titleSpr:setSpriteFrame(spr)
	end
    self.m_lblTitle:setString(data.num .. "/" .. data.total)
	self.num = atoi(data.num)
	self.m_lblDes:setSystemFontSize(16)

	local name = getLang(data.title)
	local len = LuaController:call("getStringLength", name)
	if len > 20 then
		self.m_lblDes:setSystemFontSize(12)
        -- name = CCCommonUtilsForLua:call("subStrByUtf8", name, 0, 20)
        -- name = name .. "..."
    end
    self.m_lblDes:setString(name)
	self.m_lblDes1:setString(name)
end
	
function PVEMiniMapBuildCell:getParentNode()
	if self.newParentNode then 
		return self.newParentNode
	end
	return nil
end

function PVEMiniMapBuildCell:onEnter()

end

function PVEMiniMapBuildCell:onExit()

end

function PVEMiniMapBuildCell:clearTipsNode()
    if self.tipsNode then
        self.tipsNode:removeFromParent()
        self.tipsNode=nil 
    end
end

function PVEMiniMapBuildCell:onTouchBegan(x, y)
	self.m_touchTimeS = WorldController:call("getInstance"):call("getTime")
	self:clearTipsNode()
	self.m_sprChoose:setVisible(false)
	local node = self:getParentNode()
	if (not node) then return false end

	if (isTouchInside(node, x, y) and isTouchInside(self.m_sprBg, x, y)) then
		self.m_touchPoint = ccp(x, y)
		self.m_sprChoose:setVisible(true)
		self:setScale(0.95)
		return true
	end
	return false
end

function PVEMiniMapBuildCell:onTouchEnded(x, y)
	local now = WorldController:call("getInstance"):call("getTime")
	local pass = now - self.m_touchTimeS
	local node = self:getParentNode()
	if (not node) then return end
	self:setScale(1.0)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if (not isTouchInside(node, x, y)) then return end
	if (isTouchInside(self.m_sprBg, x, y)) then
		
		if pass < 500 then
			if self.num <= 0 then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630354", getLang(self.data.title)))
			else
				gNotifierCenter:trigger("PVEMiniMapView:touchBuild", self.type)
			end
		else
			local curView = PopupViewController:call("getCurrentPopupView")
			if curView and not self.tipsNode then
				self.tipsNode = Drequire("game.PVE2023.PVERole.PVETouchTipsView"):create(self.data)
				curView:addChild(self.tipsNode)
				local newPos = curView:convertToNodeSpace(cc.p(x, y))
				local winsize = cc.Director:getInstance():getIFWinSize()
				local contentSize = self.tipsNode:getContentSize()
				local posX = newPos.x
				local posY = newPos.y + contentSize.height * 0.5 + 10
				local offsetX = 0
				if posX < contentSize.width * 0.5 + 10 then
					offsetX = posX - (contentSize.width * 0.5 + 10)
					posX = contentSize.width * 0.5 + 10
				elseif posX > winsize.width - (contentSize.width * 0.5 + 10) then
					offsetX = posX - (winsize.width - (contentSize.width * 0.5 + 10))
					posX = winsize.width - (contentSize.width * 0.5 + 10)
				end
				if posY > winsize.height - (contentSize.height * 0.5 + 10)then
					posY = winsize.height - (contentSize.height * 0.5 + 10)
				end
				posY = posY - TOP_OFFSET
				self.tipsNode:setOffsetX(offsetX)
				self.tipsNode:setPosition(ccp(posX, posY))
				self.tipsNode:setVisible(true)
			end
		end
	end
end

return PVEMiniMapUpNode