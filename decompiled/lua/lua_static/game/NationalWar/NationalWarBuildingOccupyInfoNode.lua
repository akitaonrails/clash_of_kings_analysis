local NationalWarBuildingOccupyInfoNode =
	class(
	"NationalWarBuildingOccupyInfoNode",
	function()
		return cc.Layer:create()
	end
)

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarBuildingOccupyInfoNode:create(info, timeConfig, extInfo, state)
	local view = NationalWarBuildingOccupyInfoNode.new()
	Drequire("game.NationalWar.NationalWarBuildingOccupyInfoNode_ui"):create(view, 0)
	if view:initView(info, timeConfig, extInfo, state) then
		return view
	end
end

function NationalWarBuildingOccupyInfoNode:initView(info, timeConfig, extInfo, state)
	self.info = info
	self.extInfo = extInfo
	if self.info.os ~= "" and self.info.os ~= "0" then
		self.ui.m_lblTitle3:setString("#" .. self.info.os)
	else
		self.ui.m_lblTitle3:setString(getLang("108714"))
	end
	self.timeConfig = timeConfig
	self.ui.m_lblTitle4:setString("")
	self.ui.m_lblTitle5:setString("")
	self.ui.m_lblTitle6:setString(getLang("9200807", tostring(self.timeConfig)))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGoto, _lang("9200805"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRecord, _lang("9200806"))
	if not nwCtl:isInNationalServerMap() then
		self.ui.m_btnRecord:setVisible(false)
	end
	self.m_endTime = math.min(tonumber(self.info.oet), tonumber(self.info.et))
	self.m_startTime = math.max(tonumber(self.info.ost), tonumber(self.info.st))

	if self.extInfo ~= nil and #self.extInfo > 0 then -- 王座占领
		self.ui.m_layerAlter:setVisible(true)
		self.ui.m_lblTitle6:setPositionY(-30)
		self.ui:setTableViewDataSource("m_listTableView", self.extInfo)
		-- 王座ID
		self.info.bId = "35013001"
	else -- 圣坛占领
		self.ui.m_layerAlter:setVisible(false)
	end

	if state == 1 then
		self:adBattleFireParticle()
	end
	
	self:update(1)
	return true
end

function NationalWarBuildingOccupyInfoNode:onEnter()
	self.m_entryId =
		self:getScheduler():scheduleScriptFunc(
		function(dt)
			self:update(dt)
		end,
		1,
		false
	)
end

function NationalWarBuildingOccupyInfoNode:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function NationalWarBuildingOccupyInfoNode:update(dt)
	if self.m_endTime and self.m_startTime and self.m_startTime < self.m_endTime then
		local now = WorldController:call("getInstance"):call("getTime")
		local occupyTime = now - self.m_startTime
		if self.info.os ~= "" and self.info.os ~= "0" then
			occupyTime = now - self.m_startTime
			occupyTime = math.min(occupyTime, self.timeConfig * 60000)
		else
			occupyTime = 0
		end
		local totalTime = self.timeConfig * 60000
		if occupyTime > 0 then
			occupyTime = math.min(occupyTime, totalTime)
			self.ui.m_lblTitle4:setString(CC_SECTOA(occupyTime / 1000))
			self.ui.m_lblTitle5:setString(tostring(math.min(math.floor(occupyTime * 100 / totalTime), 100)) .. "%")
			self.ui.m_progress:setScaleX(math.min(occupyTime / totalTime, 1))
		else
			self.ui.m_lblTitle4:setString("00:00:00")
			self.ui.m_lblTitle5:setString("0%")
			self.ui.m_progress:setScaleX(0)
		end
	end
end

function NationalWarBuildingOccupyInfoNode:onClickGoto()
	local pointX = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(self.info.bId), "x")
	local pointY = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(self.info.bId), "y")
	local pos = ccp(tonumber(pointX), tonumber(pointY))
	nwCtl:gotoNaitonalWarServerMap(pos)
end

function NationalWarBuildingOccupyInfoNode:onClickRecord()
	local view = Drequire("game.NationalWar.NationalWarBuildingOccupyRecordView"):create()
	if view then
		PopupViewController:addPopupView(view)
	end
end

function NationalWarBuildingOccupyInfoNode:adBattleFireParticle()
    local sp = CCLoadSprite:createSprite("BG_csm_fire.png")
    --保护
    if sp:getContentSize().width > 10 then
		local bg = CCLoadSprite:call("createScale9Sprite", "BG_csm_fire.png")
		bg:ignoreAnchorPointForPosition(true)
        bg:setContentSize(cc.size(590, 160))
        self.ui.m_fireBgNode:removeAllChildren()
        self.ui.m_fireBgNode:addChild(bg)

        local path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/CSBEffect/"
        local format = path .. "zcfire_%d"
        for index = 1, 16 do 
            if self.ui["m_fireNode" .. index] then
                local path = string.format(format , index)
                local par = ParticleController:call("createParticleForLua", path)
                self.ui["m_fireNode" .. index]:removeAllChildren()
                self.ui["m_fireNode" .. index]:addChild(par)
            end
        end
    end
end

return NationalWarBuildingOccupyInfoNode
