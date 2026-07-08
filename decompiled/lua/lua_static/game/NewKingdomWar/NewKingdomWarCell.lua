local NewKingdomWarCell = class("NewKingdomWarCell", function()
    return cc.Layer:create()
end)

function NewKingdomWarCell:create(idx)
    local ret = NewKingdomWarCell.new()
    Drequire("game.NewKingdomWar.NewKingdomWarCell_ui"):create(ret)
    return ret
end

function NewKingdomWarCell:refreshCell(info , idx)
	self.m_info = info
	-- dump(self.m_info, "NewKingdomWarCell:refreshCell")
	local name = ""
	if self.m_info.name then
		name = tostring(self.m_info.name)
	end
	local picName = ""
	if self.m_info.icon then 
		picName = tostring(self.m_info.icon) .. ".png"
	end
	self.m_time = 0
	if self.m_info.time then
		self.m_time = tonumber(self.m_info.time)/1000
	end
	local rank = 0
	if self.m_info.rank then
		rank = tonumber(self.m_info.rank)
	end
	local server = 0
	if self.m_info.server then
		server = tonumber(self.m_info.server)
	end
	
	if self.m_info.curId then
		self.m_curId = self.m_info.curId
	end
	if self.m_info.id then
		self.m_id = self.m_info.id 
	end
	if self.m_info.type then
		self.m_type = self.m_info.type
	end
	if self.m_info.picVer then
		self.m_picVer = self.m_info.picVer
	end
	-- local img = CCLoadSprite:call("createScale9Sprite", picName)

	if picName == ".png" then
		-- MyPrint("NewKingdomWarCell:refreshCell m_type", self.m_type)
		if tonumber(self.m_type) == 0 then
			picName = "g044.png"
		elseif tonumber(self.m_type) == 1 then 
			picName = "Allance_flay.png"
		end
	end
	-- MyPrint("NewKingdomWarCell:refreshCell picName", picName)
	local img = CCLoadSprite:call("createSprite", picName)
	CCCommonUtilsForLua:call("setSpriteMaxSize", img, 60, true)
	self.ui.m_headNode:addChild(img)
	-- MyPrint("getCustomPicUrl", CCCommonUtilsForLua:call("isUseCustomPic", tonumber(self.m_picVer)))
	if CCCommonUtilsForLua:call("isUseCustomPic", tonumber(self.m_picVer)) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        local picVer = tonumber(self.m_picVer)
        local uid = tostring(self.m_id)
        local url = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
        MyPrint("getCustomPicUrl",uid, picVer, url)
        self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_headNode, url, 1.0, 60, true)
    end

	self.ui.m_allianceLabel:setString(name)
	self.ui.m_timeLabel:setString(format_time(self.m_time))
	if rank == 1 then
		self.ui.m_numSprite1:setVisible(true)
		self.ui.m_numSprite2:setVisible(false)
		self.ui.m_numSprite3:setVisible(false)
		self.ui.m_numLabel:setVisible(false)
	elseif rank == 2 then
		self.ui.m_numSprite1:setVisible(false)
		self.ui.m_numSprite2:setVisible(true)
		self.ui.m_numSprite3:setVisible(false)
		self.ui.m_numLabel:setVisible(false)
	elseif rank == 3 then
		self.ui.m_numSprite1:setVisible(false)
		self.ui.m_numSprite2:setVisible(false)
		self.ui.m_numSprite3:setVisible(true)
		self.ui.m_numLabel:setVisible(false)
	else
		self.ui.m_numSprite1:setVisible(false)
		self.ui.m_numSprite2:setVisible(false)
		self.ui.m_numSprite3:setVisible(false)
		self.ui.m_numLabel:setVisible(true)
		self.ui.m_numLabel:setString(tostring(rank))
	end
	self.ui.m_timeLabel:setVisible(false) -- 孙博171102提需求暂时隐藏占领时间显示
end

function NewKingdomWarCell:onEnter(  )
	self.m_entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  ) self:onEnterFrame() end, 1.0, false))
end

function NewKingdomWarCell:onExit( )
	self:getScheduler():unscheduleScriptEntry(self.m_entry)
end

function NewKingdomWarCell:onEnterFrame()

	if self.m_id == self.m_curId then
		self.m_time = self.m_time + 1
		self.ui.m_timeLabel:setString(format_time(self.m_time))
	end
	
	
end


return NewKingdomWarCell