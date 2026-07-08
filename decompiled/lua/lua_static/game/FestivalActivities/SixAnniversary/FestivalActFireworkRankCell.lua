--烟花排行榜cell
local  FestivalActFireworkRankCell = class(" FestivalActFireworkRankCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)
function  FestivalActFireworkRankCell:create()
	local cell =  FestivalActFireworkRankCell.new()
	return cell	
end
	
function  FestivalActFireworkRankCell:ctor()
	 Drequire("game.FestivalActivities.SixAnniversary.FestivalActFireworkRankCell_ui"):create(self)
end


function  FestivalActFireworkRankCell:refreshCell(info , idx)
	
    self.info = info
    local bgSF = CCLoadSprite:call("getSF", info.bg)
   
    if bgSF then
        self.ui.m_nodeBg:removeAllChildren()
        self.ui.m_nodeBg:addChild(CCLoadSprite:call("createSprite",info.bg))
    end
	self.ui.m_headIconNode:removeAllChildren()
    local sf = CCLoadSprite:call("getSF",info.pic..".png")
    local pic = sf and info.pic..".png" or "g044.png"
    
    local icon = CCLoadSprite:call("createSprite",pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 48, true)
    self.ui.m_headIconNode:addChild(icon)
    local headImgNode = HFHeadImgNode:call("create")
    if CCCommonUtilsForLua:call("isUseCustomPic", info.picVer) then
        if headImgNode then
            headImgNode:call("initHeadImgUrl2", self.ui.m_headIconNode, CCCommonUtilsForLua:call("getCustomPicUrl", info.uid, info.picVer), 1.0, 48, true)
        end
    end
    local name = info.name
    if info.allianceName and info.allianceName ~= "" then
        name = table.concat({"[",info.allianceName,"]",name})
    end
    self.ui.m_lbName:setString(name )
    self.ui.m_lbCount:setString(info.count)
     --创建道具
     self.ui.m_nodeItem:removeAllChildren()
     if info.itemId ~= "" then
        LibaoCommonFunc.createItemInfoShow({type = 0,itemId = info.itemId}, self.ui.m_nodeItem, 64, nil, nil, nil, true)
        self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
     end
     self.ui.m_lbRank:setString(info.rank)
     self.ui.m_nodeRank:removeAllChildren()
     self.ui.m_nodeRank:addChild(CCLoadSprite:call("createSprite",info.rank..".png"))
     self.ui.m_sprNo1:setVisible(info.rank == 1)
end




return  FestivalActFireworkRankCell
