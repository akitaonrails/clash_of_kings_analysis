-- @Author: yanwei
-- @Date: 2020-11-23 10:18:30
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-04 16:50:24
-- 扫货展示结果cell
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionSearchResultCell = class('FTAuctionSearchResultCell', CCTableViewCell)
function FTAuctionSearchResultCell:create( sumNum, tpe )
	-- body
	local view = FTAuctionSearchResultCell.new()
	CCBLoadFile('FTAuctionSearchResultCell', view)
	if view:initView(sumNum, tpe) then
		return view
	end
end

function FTAuctionSearchResultCell:initView( sumNum, tpe )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_sumNum = sumNum
    self.m_type = tpe --1竞拍 2购买
    self.control = FormationTrainCtr:getInstance()
    self.FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
	return true
end
--[[
	name 玩家名字
	price 出价金额
	time 出价时间
]]
function FTAuctionSearchResultCell:refreshCell(info , idx, nowCost)
    local ftObj = info.ftObj
    self.FTIconBase:setNormalPros({
        icon = self.m_icon, 
        bg = self.m_kuang_bg, 
        name_pos = self.m_name, 
        pros = self.m_prosNode,
    }, ftObj)
    local dialog = getLang("6100032")--6100032	购买第{0}个阵法，花费{1}白金币，已花费{2}白金币，还需要购买{3}个。
    local values = {idx+1, info.buyPrice, nowCost, self.m_sumNum-idx-1}
    local auctPrice = tonumber(info.auctionPrice) or 0
    if auctPrice == 0 then
        auctPrice = tonumber(info.initPrice)
    end
    if self.m_type == 1 then
        values = {idx+1, auctPrice, nowCost, self.m_sumNum-idx-1}
        dialog = getLang('52082008')--52082008=竞拍第{0}个阵法，花费{1}白金币，已花费{2}白金币，还需要竞拍{3}个。
    end
    if idx+1>=self.m_sumNum then
        dialog = getLang("6100033")--6100033	购买第{0}个阵法，花费{1}白金币，已花费{2}白金币，购买完成。
        values = {idx+1, info.buyPrice, nowCost}
        if self.m_type == 1 then
            values = {idx+1, auctPrice, nowCost}
            dialog = getLang('52082009')--52082009=竞拍第{0}个阵法，花费{1}白金币，已花费{2}白金币，竞拍完成
        end
    end
    if self.m_richText then
        self.m_richText:removeFromParent()
    end
    local label1 = IFHyperlinkText:call("create", self:dealLinkText(dialog, values), cc.size(360,0), false, false)
    label1:setAnchorPoint(cc.p(0, 0.5))
    self.m_lblDesc:getParent():addChild(label1)
    label1:setPosition(self.m_lblDesc:getPosition())
    self.m_richText = label1

    self.m_bg:setVisible(idx%2 == 0)
end

function FTAuctionSearchResultCell:dealLinkText( dialog, values )
    local pos = string.find(dialog, '{0}')
    if not pos then
        return dialog
    end
    local num = 0 --处理第几个参数
    local idx = 0 --处理的字符下标
    local content = {}
    table.insert(content, '<s 20>')
    while(pos) do
        local str = string.sub(dialog, idx, pos-1)
        table.insert(content, '<c ECDCB0FF>')
        table.insert(content, str)
        table.insert(content, '<c FF0000FF>')
        table.insert(content, values[num+1])

        idx = pos + 3
        num = num+1
        pos = string.find(dialog, '{'..num..'}')
    end
    local str = string.sub(dialog, idx)
    table.insert(content, '<s 20><c ECDCB0FF>')
    table.insert(content, str)
    content = table.concat(content, '')
    Dprint('FTAuctionSearchResultCell:', content)
    return content
end

function FTAuctionSearchResultCell:onEnter(  )
	
end

function FTAuctionSearchResultCell:onExit(  )
	
end

return FTAuctionSearchResultCell