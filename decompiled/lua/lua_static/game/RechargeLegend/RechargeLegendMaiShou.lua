-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-19 10:45:19
local RechargeLegendMaiShou = class("RechargeLegendMaiShou", cc.Node)

function RechargeLegendMaiShou:create(txt_arr)
    local view = RechargeLegendMaiShou.new()
    if view:initView(txt_arr) then return view end
end

function RechargeLegendMaiShou:initView(txt_arr)
	local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/RechargeLegendMaiShou.ccbi"
    local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
    if ccbNode == nil then
        dump("RechargeLegendMaiShou loadccb error")
        return false
    end

    self:addChild(ccbNode)
    self:setTxt(txt_arr)
    return true
end

function RechargeLegendMaiShou:setTxt( txt_arr )
    utils.dump(txt_arr,"RechargeLegendMaiShou:setTxt")
    if table.isNilOrEmpty(txt_arr) then
        return
    end
    local t1,t2 = unpack(txt_arr)
    self.m_txt1:setString(CC_CMDITOA(t1))
    self.m_txt2:setString(getLang(t2))
end

function RechargeLegendMaiShou:setHighLight( isAct )
    if isAct then
        local txt_arr = {self.m_txt1,self.m_txt2}
        for i,v in ipairs(txt_arr) do
            v:runAction(cc.Sequence:create(cc.ScaleTo:create(0.5,1.2),cc.ScaleTo:create(1,0.9),
                cc.ScaleTo:create(0.5,1)))
        end
    end
end

return RechargeLegendMaiShou