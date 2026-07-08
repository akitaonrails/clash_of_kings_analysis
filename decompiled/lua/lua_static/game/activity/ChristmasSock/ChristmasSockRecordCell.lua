local ChristmasSockRecordCell = class("ChristmasSockRecordCell",
	function() 
		return cc.Layer:create()
	end
)
function ChristmasSockRecordCell:create(idx)
    local view = ChristmasSockRecordCell.new()
    Drequire("game.activity.ChristmasSock.ChristmasSockRecordCell_ui"):create(view, 0)
    return view
end

function ChristmasSockRecordCell:refreshCell(info, idx)    
    if idx % 2 == 0 then
        self.ui.m_bg:setVisible(false)
    else
        self.ui.m_bg:setVisible(true)
    end
    local userName = info.userName == "NPC" and getLang("3000002") or info.userName
    self.ui.m_titleNode:removeAllChildren()
    --self.ui.m_labelName:setString(getLang("52665525",info.receiverUserName,userName))
    local node =  self.ui.m_rootNode:getChildByTag(666)
    if node then
        node:removeFromParent()
    end
    local pLabel = IFHyperlinkText:call("create", getLang("52665525",info.receiverUserName,userName), cc.size(400,0), true)
    pLabel:setAnchorPoint(cc.p(0,0.5))
    pLabel:setPosition( self.ui.m_labelName:getPosition())
    pLabel:setTag(666)
    self.ui.m_rootNode:addChild(pLabel)
    --时间
    local time = info.receiveTime/1000 or 0
    local now = getTimeStamp()
    if now > time then
        local left = now - time
        if left < 60  then
            self.ui.m_labelTime:setString(getLang("112136")) -- 刚刚
        elseif left < 3600 then --分钟
           local minite =  math.floor(left / 60)
            self.ui.m_labelTime:setString(minite..getLang('112137')) --几分钟前
        elseif left < 86400 then
            local hour = math.floor(left / 3600)
            self.ui.m_labelTime:setString(getLang('3200099', hour))  --3200099={0}小时前
        else
            local day = math.floor(left / 86400)
            self.ui.m_labelTime:setString(getLang('3200097', day))  --3200097={0}天前
        end
    end
end

return ChristmasSockRecordCell
