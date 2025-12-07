// ... existing code ...
    @Select(" <script>\n" +
            "            SELECT  * FROM book\n" +
            "            <where>\n" +
            "                <if test=\"name != null and name.trim()!=''\">\n" +
            "                    book_name like concat('%',#{name},'%')\n" +
            "                </if>\n" +
            "                <if test=\"author != null and author.trim()!=''\">\n" +
            "                    book_author like concat('%',#{author},'%')\n" +
            "                </if>\n" +
            "                <if test=\"press != null and press.trim()!=''\">\n" +
            "                    book_press like concat('%',#{press},'%')\n" +
            "                </if>\n" +
            "            </where>\n" +
            "            order by book_status\n" +
            "        </script>")
// ... existing code ...