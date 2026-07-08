local QueenWorldCupRankRewardCell = class("QueenWorldCupRankRewardCell", function()
    return cc.Layer:create()
end)

QueenWorldCupRankRewardCell.__index = QueenWorldCupRankRewardCell

function QueenWorldCupRankRewardCell:create(info)
	local view = QueenWorldCupRankRewardCell.new()
    Drequire("game.QueenWorldCup.QueenWorldCupRankRewardCell_ui"):create(view)
    if view:initView(info) then
		return view
	end
end

function QueenWorldCupRankRewardCell:initView(info)
    self.m_info = info
    self:refreshCell()
	return true
end

function QueenWorldCupRankRewardCell:refreshCell()
    local sprFrameFile = ""
    local bgFrameFile = ""
    if tonumber(self.m_info.rank) == 1 then
        sprFrameFile = "Alliance_Ranking2.png"
        bgFrameFile = "rank_bg_1.png"
    elseif tonumber(self.m_info.rank) == 2 then
        sprFrameFile = "Alliance_Ranking3.png"
        bgFrameFile = "rank_bg_2.png"
    else
        sprFrameFile = "Alliance_Ranking4.png"
        bgFrameFile = "rank_bg_3.png"
    end
    local ret = CCLoadSprite:call("getSF", sprFrameFile)
    if ret then
        self.ui.m_sprRank:setSpriteFrame(ret)
    end

    local retbg = CCLoadSprite:call("getSF", bgFrameFile)
    if retbg then
        self.ui.m_sprBg:setSpriteFrame(retbg)
    end

    if self.m_info.goods then
        local goodsArr = string.split(self.m_info.goods, ";")
        local retCastle = CCLoadSprite:call("getSF", self.m_info.skinPic .. ".png")
        if retCastle then
            self.ui.m_sprCastle:setSpriteFrame(retCastle)
        end
        
        self.ui.m_lblCastleDes:setString(getLang(self.m_info.skinName))
        
        -- 道具奖励
        for i=1, #goodsArr do
            self.ui["m_iconSpNode" .. i]:removeAllChildren()

            local itemData = {type = 0, itemId = goodsArr[i], num = 1}
            LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_iconSpNode" .. i], 90, nil, nil, nil, true)

        end
    end
end

return QueenWorldCupRankRewardCell