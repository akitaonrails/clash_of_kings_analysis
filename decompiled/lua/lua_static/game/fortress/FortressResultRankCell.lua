--烟花排行榜cell
local FortressResultRankCell = class("FortressResultRankCell", function() return cc.Layer:create() end)

function FortressResultRankCell:create()
	local cell = FortressResultRankCell.new()
	return cell	
end
	
function FortressResultRankCell:ctor()
	 Drequire("game.fortress.FortressResultRankCell_ui"):create(self)
end

function FortressResultRankCell:refreshCell(info, idx)
    self.info = info
   
    for i = 1, 2 do
       self.ui["m_node"..i]:setVisible( info[i] ~= nil)
       if info[i] then
            local data = info[i]
            --排名
            self.ui["m_nodeRankSpr"..i]:removeAllChildren()
            if idx > 3 then
                self.ui["m_lbRank"..i]:setString(idx )
            elseif idx > 0 then
                local sprName = string.format("fortress_0%d.png", idx)
                local spr = CCLoadSprite:call("createSprite", sprName)
                self.ui["m_nodeRankSpr"..i]:addChild(spr)
            end
            --头像
            self.ui["m_headIconNode"..i]:removeAllChildren()
            
            local sf = CCLoadSprite:call("getSF",data.pic..".png")
            local pic = sf and data.pic..".png" or "g044.png"
            
            local icon = CCLoadSprite:call("createSprite",pic)
            CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 30, true)
            self.ui["m_headIconNode"..i]:addChild(icon)
            local headImgNode = HFHeadImgNode:call("create")
            if CCCommonUtilsForLua:call("isUseCustomPic", data.picVer) then
                if headImgNode then
                    headImgNode:call("initHeadImgUrl2",  self.ui["m_headIconNode"..i], CCCommonUtilsForLua:call("getCustomPicUrl", data.uid, data.picVer), 1.0, 30, true)
                end
            end
            local name = data.name
            if data.allianceName and data.allianceName ~= "" then
                name = table.concat({"[",data.allianceName,"]",name})
            end
            self.ui["m_lbName"..i]:setString(name )
            self.ui["m_lbCount"..i]:setString(CC_ITOA_K(tonumber(data.score) or 0))
       end
    end
end

function FortressResultRankCell:getHeight()
    return self.ui.m_layerRoot:getContentSize().height
end

return FortressResultRankCell