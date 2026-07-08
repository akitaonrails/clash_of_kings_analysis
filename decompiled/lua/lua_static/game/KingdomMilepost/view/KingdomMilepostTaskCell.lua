local Utils = Drequire('game.formationTrain.utils.Utils')

local KingdomMilepostTaskCell = class("KingdomMilepostTaskCell", function (  )
	return cc.Layer:create()
end)

function KingdomMilepostTaskCell:create(ui)
	local view = KingdomMilepostTaskCell.new()
	Drequire("game.KingdomMilepost.view.KingdomMilepostTaskCell_ui"):create(view, 0)
	view:initView()
	return view
end


function KingdomMilepostTaskCell:initView()

	local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_bigTouchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_bigTouchLayer:setTouchEnabled(true)
     self.ui.m_bigTouchLayer:setSwallowsTouches(false)
	 self.m_bigTouchLayerEnable = false

     self.ui.m_minTouchLayer1:registerScriptTouchHandler(touchHandle)
     self.ui.m_minTouchLayer1:setTouchEnabled(true)
     self.ui.m_minTouchLayer1:setSwallowsTouches(false)
	 self.m_minTouchLayerEnable1 = false

     self.ui.m_minTouchLayer2:registerScriptTouchHandler(touchHandle)
     self.ui.m_minTouchLayer2:setTouchEnabled(true)
     self.ui.m_minTouchLayer2:setSwallowsTouches(false)
	 self.m_minTouchLayerEnable2 = false
	 
	--  self.ui.m_bigTouchLayer:unregisterScriptTouchHandler()
	--  self.ui.m_minTouchLayer1:unregisterScriptTouchHandler()
	--  self.ui.m_minTouchLayer2:unregisterScriptTouchHandler()
end

--[[
	任务数据结构
	分为两种，一种是 大长条类型，另外一种是小卡片类型，小卡片可显示1-2个
	KingdomMilepostTaskCellData
	{
		{},{
			id="53132102"
            task_type="1"
            task_para="1000"
            task_num="100"
            count_type="1"
            total_star="2"
            rewardid="45035621"
            gotype="2"
            gotype_para="13"
            des="683953"
            fix_mum="0" 
            type="1"
            story_des="683954" 
            order="3" 
            show_type="1" 1表示小，2大
			icon
		}
	}
]]
function KingdomMilepostTaskCell:refreshCell(info, idx)
	self.m_bigTouchLayerEnable = false
	self.m_minTouchLayerEnable1 = false
	self.m_minTouchLayerEnable2 = false

	if #info >= 1 then 
		self.data = info
		self:switchShowType(info[1].show_type, #info)
		if info[1].show_type == "1" then 
			self:updateShowType1(info)
		end
		if info[1].show_type == "2" then 
			self:updateShowType2(info[1])
		end
	end
end

function KingdomMilepostTaskCell:subTaskRewardGettedHandle(taskId)
	dump(taskId)
	dump(self.data)
	if self.data[1].show_type == "1" then 
		--小卡片
		if self.data[1].id == taskId then 
			self.ui["m_minRedPoint1"]:setVisible(false)
		end
		if self.data[2] ~= nil and self.data[2].id == taskId then 
			self.ui["m_minRedPoint2"]:setVisible(false)
		end
	end
	if self.data[1].show_type == "2" then 
		--大卡片
		if self.data[1].id == taskId then 
			self.ui["m_bigRedPoint"]:setVisible(false)
		end
	end
end

--小卡片
function KingdomMilepostTaskCell:updateShowType1(data)
	if self.progressGroup == nil then 
		self.progressGroup = {}
	end
	for i, v in pairs(data) do
		-- self.ui["m_minTouchLayer"..i]:setTouchEnabled(true)
		self["m_minTouchLayerEnable"..i] = true
		local icon = utils.getSafeSprite( v.icon..".png", "wangguorenwu_renwu_icon2.png" )
		local iconSize = icon:getContentSize()
		if iconSize.height > 114 then 
			icon:setScale(114/iconSize.height)
		end
		self.ui["m_minIcon"..i]:removeAllChildren()
		self.ui["m_minIcon"..i]:addChild(icon)
		self.ui["m_minDes"..i]:setString(getLang(v.des, v.task_num, v.task_para))

		--处理进度条，这里需要注意下，进度条是两个进度，需要根据task_grade属性来进行判定，如果有2个阶段，则显示一个进度条，如果有3个阶段，则显示2个进度条
		if  v.task_grade == nil or #v.task_grade == 0 then 
			self.ui["m_minStarGroup"..i]:setVisible(false)
			self.ui["m_progressC"..i]:setVisible(false)
		else
			self.ui["m_minStarGroup"..i]:setVisible(true)
			self.progressGroup['progress'..i] = Drequire("game.components.DoubleProgress").new()
			self.progressGroup['progress'..i]:create(self.ui["m_minProgressA"..i], self.ui["m_minProgress"..i], v.task_grade[2].min, v.task_grade[3].max)
			self.progressGroup['progress'..i]:setProgress(v.process/v.task_num*100)
		end

		self.ui["m_minRedPoint"..i]:setVisible(v.isReceived==false and (v.process/v.task_num)>=1)

		local total_star = v.total_star
		local starNum = v.starNum

		if v.stageStatus == 0 then 
			self.progressGroup['progress'..i]:setProgress(0)
			self.ui["m_minRedPoint"..i]:setVisible(false)
			starNum = 0
		end

		self.ui["m_minAnim"..i]:removeAllChildren()
		self.ui["m_minBottom"..i]:setVisible(true)
		if v.stageStatus == 1 then 
			--当前阶段进行中
			local spine = Utils.createSpineLocal("Spine/Dungeon/kingdom_bar1", "animation", "Dungeon_face/sk_kingdom_bar1")
			if spine then 
				self.ui["m_minBottom"..i]:setVisible(false)
				dump(spine)
				self.ui["m_minAnim"..i]:addChild(spine)
				-- spine:setAnimation(0, "animation", true)
			end

			starNum = math.floor(v.process/v.task_num)
		end

		for index = 2, 1,-1 do
			local sc = string.join("", "m_minStarC", i, "_", index)
			local ms = string.join("", "m_minStar", i, "_", index)
			self.ui[sc]:setVisible( index <= total_star) --处理星星编辑是否显示
			self.ui[ms]:setVisible( index <= starNum ) --处理星星是否获得
		end
	end
end

--大长条
function KingdomMilepostTaskCell:updateShowType2(data)
	if self.progressGroup == nil then 
		self.progressGroup = {}
	end
	-- self.ui.m_bigTouchLayer:setTouchEnabled(true)
	self.m_bigTouchLayerEnable = true
	local icon = utils.getSafeSprite( data.icon..".png", "wangguorenwu_renwu_icon2.png" )
	self.ui.m_bigIcon:removeAllChildren()
	self.ui.m_bigIcon:addChild( icon )
	self.ui.m_bigDes:setString(getLang(data.des, data.task_num, data.task_para))
	self.ui["m_bigRedPoint"]:setVisible(data.isReceived==false and (data.process/data.task_num)>=1)

	if  data.task_grade == nil or #data.task_grade == 0 then 
		self.ui["m_bigProgressC"]:setVisible(false)
		self.ui["m_bigStarGroup"]:setVisible(false)
	else
		self.progressGroup['bigProgress'] = Drequire("game.components.DoubleProgress").new()
		self.progressGroup['bigProgress']:create(self.ui["m_bigProgressA"], self.ui["m_bigProgressB"], data.task_grade[2].min, data.task_grade[3].max)
		self.progressGroup['bigProgress']:setProgress(data.process/data.task_num*100)

		self.ui["m_bigStarGroup"]:setVisible(true)

		local total_star = data.total_star
		local starNum = data.starNum
		for index = 2, 1,-1 do
			self.ui["m_bigStarC" .. index]:setVisible( index <= total_star) --处理星星编辑是否显示
			if data.stageStatus == 0 then 
				self.ui["m_bigStar" .. index]:setVisible(false)
			else
				self.ui["m_bigStar" .. index]:setVisible( index <= starNum ) --处理星星是否获得
			end
		end
	end

	if data.stageStatus == 0 then 
		self.ui["m_bigRedPoint"]:setVisible(false)
		if self.progressGroup['bigProgress'] ~= nil then 
			self.progressGroup['bigProgress']:setProgress(0)
		end
	end

	self.ui.m_bigAnim:removeAllChildren()
	self.ui.m_bigBgRight:setVisible(true)
	self.ui.m_bigBgLeft:setVisible(true)

	if data.stageStatus == 1 then 
		local spine = Utils.createSpineLocal("Spine/Dungeon/kingdom_bar2", "animation", "Dungeon_face/sk_kingdom_bar2")
        if spine then 
            self.ui.m_bigBgRight:setVisible(false)
			self.ui.m_bigBgLeft:setVisible(false)
            self.ui.m_bigAnim:addChild(spine)
            -- spine:setAnimation(0, "animation", true)
        end
	end
end

function KingdomMilepostTaskCell:switchShowType(showType, dataLen)
	--大长条类型
	if showType == "2" then 
		self.ui.m_bigNode:setVisible(true)
		self.ui.m_minNode:setVisible(false)
	end
	--小卡片类型
	if showType == "1" then
		self.ui.m_bigNode:setVisible(false)
		self.ui.m_minNode:setVisible(true)
		--默认 m_leftNode左侧的卡片显示，右侧的根据数据数量决定是否显示
		self.ui.m_rightNode:setVisible( dataLen > 1 )
	end
end


function KingdomMilepostTaskCell:onTouchBegan( x, y )
	self.touchType = 0
	self.startTouchPt = cc.p(x, y)
	if isTouchInside( self.ui.m_bigTouchLayer, x ,y) and self.m_bigTouchLayerEnable and self.touchType == 0 then
		self.touchType = 1
		return true
	end
    if isTouchInside( self.ui.m_minTouchLayer1, x ,y) and self.m_minTouchLayerEnable1 and self.touchType == 0 then
		self.touchType = 1
		return true
	end
    if isTouchInside( self.ui.m_minTouchLayer2, x ,y) and self.m_minTouchLayerEnable2 and self.touchType == 0 then
		self.touchType = 1
		return true
	end
	return false
end

function KingdomMilepostTaskCell:onTouchEnded (x, y)
    
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end

	dump(self.m_bigTouchLayerEnable)
	dump(self.m_minTouchLayerEnable1)
	dump(self.m_minTouchLayerEnable2)


    if  touchInside(  self.ui.m_bigTouchLayer, x, y ) and self.m_bigTouchLayerEnable and self.touchType == 1 then
        
		if self.data[1].stageStatus == 0 then 
			CCCommonUtilsForLua:call("flyHint", "","",getLang("683914")) 
		else
			dump(self.data[1].id)
			KingdomMilepostController.getInstance():showTaskDetails(self.data[1].id, self)
		end
		self.touchType = 0
        return
    end

    if  touchInside(  self.ui.m_minTouchLayer1, x, y ) and self.m_minTouchLayerEnable1 and self.touchType == 1 then
        if self.data[1].stageStatus == 0 then 
			CCCommonUtilsForLua:call("flyHint", "","",getLang("683914")) 
		else
			dump(self.data[1].id)
			KingdomMilepostController.getInstance():showTaskDetails(self.data[1].id, self)
		end
		self.touchType = 0
        return
    end

    if  touchInside(  self.ui.m_minTouchLayer2, x, y ) and self.m_minTouchLayerEnable2 and self.touchType == 1 then
		if self.data[2] ~= nil then 
			if self.data[2].stageStatus == 0 then 
				CCCommonUtilsForLua:call("flyHint", "","",getLang("683914")) 
			else
				dump(self.data[2].id)
				KingdomMilepostController.getInstance():showTaskDetails(self.data[2].id, self)
			end
		end
		self.touchType = 0
        return
    end
end

return KingdomMilepostTaskCell