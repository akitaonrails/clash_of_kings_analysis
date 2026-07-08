local AncestralBossBuffCell = class("AncestralBossBuffCell_ui", cc.TableViewCell)

function AncestralBossBuffCell:create()
    local cell = AncestralBossBuffCell.new()
    Drequire("game.Battlefield.AncestralBossBuffCell_ui"):create(cell, 0)
    return cell
end

function AncestralBossBuffCell:refreshCell(data, idx)
    self.data = data

    local name = string.format("(%s)%s", data.kingdom, data.name)
    -- self.ui.m_titleTxt:setString(getLang("3200146", name))  --3200146={0}获得了以下属性加成！

    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local _playerUid = _playerInfo:getProperty("uid")
    local _titleText = ''
    if data.uid == _playerUid then
        _titleText = "<s 20><c ffff00ff>"
    else
        _titleText = "<s 20><c ff0000ff>"
    end
    _titleText = _titleText..name..'<c ffffffff>'..getLang("3200146", '')
    local _title = IFHyperlinkText:call("create", _titleText, cc.size(600,0), true)
    self.ui.m_nodeTitle:removeAllChildren()
    self.ui.m_nodeTitle:addChild(_title)


    local bossId = self.data.id
    local iconPath = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", bossId, "castle_icon")
    local icon = CCLoadSprite:createSprite(iconPath .. ".png")
    CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 180, false)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)

    local buffText = BattlefieldController.getInstance():generateBossBuffText(bossId)
    self.ui.m_buffTxt:setString(buffText)
   
    self:onEnterFrame()
end

function AncestralBossBuffCell:onEnter( ... )
	local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
end

function AncestralBossBuffCell:onExit( ... )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function AncestralBossBuffCell:onEnterFrame()
    local now = GlobalData:call("getTimeStamp")
    local remain = atoi(self.data.endTime) - now
    if remain > 0 then
        self.ui.m_timeTxt:setString(getLang("3200147", format_time(remain)))
    else
        CCSafeNotificationCenter:postNotification("AncestralBossBuffView:refreshView")
    end
end

return AncestralBossBuffCell