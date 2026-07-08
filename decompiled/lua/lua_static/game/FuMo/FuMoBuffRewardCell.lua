
local FuMoBuffRewardCell = class("FuMoBuffRewardCell", function()
    return cc.Layer:create()
end)

function FuMoBuffRewardCell:create()
    local ret = FuMoBuffRewardCell.new()
    require("game.FuMo.FuMoBuffRewardCell_ui"):create(ret)
    return ret
end

function FuMoBuffRewardCell:refreshCell(info , idx)
	-- dump(info,"FuMoBuffRewardCell:refreshCell+++"..idx)
    if not info.skill_dialog then 
        return
    end

    local function createCell(indx, level, icon, bufdes,curSkilLv,isCurLevel)
    	self.ui.m_numLabel:setString(getLang("102272",level)) --102272=Lv{0}
    	local proxy = cc.CCBProxy:create()
	    local ccbiURL = "ccbi/DressIntroductionRewardIcon.ccbi"
	    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
	    if nodeccb == nil then
	        -- dump("DressIntroductionRewardIcon.ccbi loadccb error+++")
	        return false
	    else
	        -- dump("DressIntroductionRewardIcon.ccbi loadccb done+++")
	    end
	    self:addChild(nodeccb)
	    if icon and icon ~= "" then
		    local spr = utils.getSafeSprite(icon, 'skill2_610100.png')
			if spr then
				local iconBg = CCLoadSprite:createSprite("flag_box.png")
				if iconBg then
					iconBg:setScale(0.7)
					self.m_iconNode:addChild(iconBg)
				end
				spr:setScale(0.34)
				self.m_iconNode:addChild(spr)
			end
		end
	  	nodeccb:setPosition(150,30+60*(indx-1))
	  	table.insert(self.ccbNodes, nodeccb)
	    self.m_desLabel:setString(getLang( bufdes, curSkilLv) )
    	self.ui.m_numLabel:setPositionY(30+60*(indx-1))
    	-- dump("myLv:"..self.myLv..",lv:"..curSkilLv)
	    if isCurLevel then
    		self.ui.m_numLabel:setColor(cc.c3b(255,255,255))
    		self.m_desLabel:setColor(cc.c3b(132,233,170))
    		self.ui.m_selectSprite:setVisible(true)
    	else
    		self.ui.m_numLabel:setColor(cc.c3b(147,147,147))
    		self.m_desLabel:setColor(cc.c3b(147,147,147))
    		self.ui.m_selectSprite:setVisible(false)
    	end
    end 

    if self.ccbNodes and #self.ccbNodes > 0 then
    	for k,node in pairs(self.ccbNodes) do
    		self:removeChild(node)
    	end
    end

    local buffList = string.split(info.skill_dialog, '|')
	local bufCount = #buffList
	if bufCount == 0 then 
		-- dump("error:empty buf+++")
		bufCount = 1
		self.ui.m_numLabel:setPositionY(30)
	end
    self.ccbNodes = {}
	
    self.ui.m_selectSprite:setPreferredSize(cc.size(520, 60*bufCount))
    self.ui.m_selectSprite:setVisible(false)

    for k, buffer in pairs(buffList) do
    	local tbl = string.split(buffer,";")
		if tbl and #tbl >=2 then 
			local level = info.level
			local buf = tbl[1]
			local icon = tbl[3] or info.add_pic
			local curSkilLv = tbl[2]
			createCell(k, level, icon..".png", buf,curSkilLv, info.isCurLevel)
		end
    end
end


return FuMoBuffRewardCell