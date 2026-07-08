local AllianceHelpCellNew = class("AllianceHelpCellNew", function()
    return cc.TableViewCell:create()
end)


function AllianceHelpCellNew:create()
    local cell = AllianceHelpCellNew.new()
    Drequire("game.alliance.AllianceHelp.AllianceHelpCellNew_ui"):create(cell)
    return cell
end

function AllianceHelpCellNew:refreshCell(info, idx)
    self.m_info = info

    local allianceHelpType = tonumber(info.qType)
    local level = tonumber(info.level)
    local progress = tonumber(info.progress)
    local buildingName = CCCommonUtilsForLua:call("getNameById", info.itemId)
    local starNum = tonumber(info.star)

    if allianceHelpType == QueueType.TYPE_BUILDING then
        local building_Miracle_open = FunBuildController:call("getInstance"):getProperty("building_Miracle_open")
		if building_Miracle_open then
			if level > 30 then
				local process = math.floor(progress / 10 + 1)
				if progress >= 1 and progress <= 10 then
					self.ui.m_descTxt:setString(getLang("115943", tostring(starNum + 1), buildingName, tostring(process)))
				else
					self.ui.m_descTxt:setString(getLang("160031", tostring(starNum + 1), buildingName))
				end
			else
				self.ui.m_descTxt:setString(getLang("115082", tostring(level), buildingName))
			end
		else
			self.ui.m_descTxt:setString(getLang("115082", tostring(level), buildingName))
		end
    elseif allianceHelpType == QueueType.TYPE_SCIENCE then
        self.ui.m_descTxt:setString(getLang("115080", buildingName))
    elseif allianceHelpType == QueueType.TYPE_FORGE then
        self.ui.m_descTxt:setString(getLang("115080", buildingName))
    elseif allianceHelpType == QueueType.TYPE_HOSPITAL then
        self.ui.m_descTxt:setString(getLang("115081"))
    elseif allianceHelpType == QueueType.TYPE_RACETECH then
        self.ui.m_descTxt:setString(getLang("123692"))
    else
        --self.ui.m_descTxt:setString(string.format("type%d", allianceHelpType))
    end
    self.ui.m_picNode:removeAllChildren()
    local portrait = nil
	if string.isNilOrEmpty(info.pic) then
		portrait = CCLoadSprite:call("createSprite", "g044.png", CCLoadSpriteType_HEAD_ICON)
	else
		local pic = info.pic .. ".png"
		portrait = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType_HEAD_ICON)
	end
    CCCommonUtilsForLua:call('setSpriteMaxSize', portrait, 95, true)

    self.ui.m_picNode:addChild(portrait)

    local m_headImgNode = HFHeadImgNode:call("create")
	if (CCCommonUtilsForLua:call("isUseCustomPic", info.picVer)) then
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			m_headImgNode:call("initHeadImgUrl2", self.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", info.senderId, info.picVer), 1.0, 95, true)
		else
			m_headImgNode:call("initHeadImgUrl2", self.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", info.senderId, info.picVer), 1.0, 95, true)
		end
	end

    self.ui.m_nameLabel:setString(info.name)

    local str = getLang("115078") .. " " .. tostring(info.nowcount) .. "/" .. tostring(info.maxcount)
	self.ui.m_progressTxt:setString(str)

    local scaleX = info.nowcount / info.maxcount
    if scaleX > 1 then scaleX = 1 end
    self.ui.m_progress:setScaleX(scaleX)
end

return AllianceHelpCellNew