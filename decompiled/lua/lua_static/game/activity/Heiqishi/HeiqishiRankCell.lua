
--黑骑士排行榜cell
local HeiqishiRankCell = class('HeiqishiRankCell', cc.TableViewCell)

function HeiqishiRankCell:create()
    local cell = HeiqishiRankCell.new()
    Drequire("game.activity.Heiqishi.HeiqishiRankCell_ui"):create(cell, 0)
    return cell
end
function HeiqishiRankCell:refreshCell(info, idx)
    self.boxClickCallBack = info.boxClickCallBack
    self.ui.m_rankLabel:setString(info.rank)
    self.ui.m_headNode:removeAllChildren()
    if info.pic then
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, info.pic, info.picfraId, info.picVer, 68)
        self.ui.m_headNode:addChild(headIcon)
    else
        local flag = AllianceFlagPar:call("create", info.icon..".png")
		flag = tolua.cast(flag, "cc.Node")
        --local pic = CCLoadSprite:createSprite(info.icon..".png")
        flag:setScale(68/flag:getContentSize().width)
        self.ui.m_headNode:addChild(flag)
    end
    self.ui.m_pNameLabel:setString(info.name)
    self.ui.m_numLabel:setString(info.killCount)
    self.ui.m_sNumLabel:setString(getLang("110023",info.serverId))
end
function HeiqishiRankCell:onRewardButtonClick()
    if self.boxClickCallBack then
        self.boxClickCallBack()
    end
end
function HeiqishiRankCell:onEnter()
    
end

function HeiqishiRankCell:onExit()
  
end

return HeiqishiRankCell