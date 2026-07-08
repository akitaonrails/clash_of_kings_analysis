local AllianceLegendMemberRankCell = class("AllianceLegendMemberRankCell", function()
        return cc.Layer:create()
    end
)

AllianceLegendMemberRankCell.__index = AllianceLegendMemberRankCell


function AllianceLegendMemberRankCell:create(idx)
	local cell = AllianceLegendMemberRankCell.new()
	Drequire("game.AllianceLegend.AllianceLegendMemberRankCell_ui"):create(cell)
	if cell:initView(idx) == false then
      return nil
    end
	return cell 
end

function AllianceLegendMemberRankCell:initView( idx )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then

		else
			return self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false) 
	return true
end

function AllianceLegendMemberRankCell:refreshCell( info, idx )
	self.m_idx = idx
	self.m_info = info 
	self.ui.m_text1:setString(self.m_info.name)
	self.ui.m_text3:setString(self.m_info.complete .. "/" .. self.m_info.receive)
	self.ui.m_text4:setString(self.m_info.score)
	local picName = self.m_info.pic .. ".png"
	local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
	CCCommonUtilsForLua:setSpriteMaxSize(pic, 60, false)
    self.ui.m_headNode:addChild(pic)

    local picVer = tonumber(self.m_info.picVer)
    local uid = self.m_info.uid
    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_headNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 60, true)
    end


    self.ui.m_sprBG1:setVisible(false)
    self.ui.m_sprBG2:setVisible(false)
    self.ui.m_sprBG3:setVisible(false)
    self.ui.m_numText:setVisible(false)
    self.ui.m_numspr1:setVisible(false)
    self.ui.m_numspr2:setVisible(false)
    self.ui.m_numspr3:setVisible(false)

    if (idx==0) then
        self.ui.m_sprBG1:setVisible(true)
        self.ui.m_numspr1:setVisible(true)
    elseif(idx==1) then
        self.ui.m_sprBG2:setVisible(true)
        self.ui.m_numspr2:setVisible(true)
    elseif(idx==2) then
        self.ui.m_sprBG3:setVisible(true)
        self.ui.m_numspr3:setVisible(true)
    else
        self.ui.m_numText:setVisible(true)    
        self.ui.m_numText:setString(CC_ITOA(idx+1))
    end
    local info_uid = self.m_info.uid
    local gd = GlobalData:call("shared")
    if (info_uid==gd:getProperty("playerInfo"):getProperty("uid")) then
        self.ui.m_selfheadSpr:setVisible(true)
        self.ui.m_otherheadSpr:setVisible(false)
        self.ui.m_sprBG4:setVisible(true)
        self.ui.m_sprBG1:setVisible(false)
        self.ui.m_sprBG2:setVisible(false)
        self.ui.m_sprBG3:setVisible(false)
        local dict = CCDictionary:create()
		dict:setObject(CCInteger:create(idx+1), "rank")
		CCSafeNotificationCenter:postNotification("alliance_legend_rank_set_self_rank", dict)
		
    else
        self.ui.m_selfheadSpr:setVisible(false)
        self.ui.m_otherheadSpr:setVisible(true)
        self.ui.m_sprBG4:setVisible(false)
    end
end


function AllianceLegendMemberRankCell:onTouchBegan( x,y )

end
function AllianceLegendMemberRankCell:onTouchEnded( x,y )

end

function AllianceLegendMemberRankCell:onEnter()
end

function AllianceLegendMemberRankCell:onExit()
end



return AllianceLegendMemberRankCell