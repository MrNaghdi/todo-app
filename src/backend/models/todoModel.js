const pool = require('../db/pool');

const getTodosByUser = async (userId) => {
    const result = await pool.query('SELECT * FROM todos WHERE user_id = $1 ORDER BY id DESC', [userId]);
    return result.rows;
};

const createTodo = async (userId, task) => {
    const result = await pool.query(
        'INSERT INTO todos (task, user_id) VALUES ($1, $2) RETURNING *',
        [task, userId]
    );
    return result.rows[0];
};

const updateTodoStatus = async (todoId, userId, completed) => {
    const result = await pool.query(
        'UPDATE todos SET completed = $1 WHERE id = $2 AND user_id = $3 RETURNING *',
        [completed, todoId, userId]
    );
    return result.rows[0];
};

const deleteTodo = async (todoId, userId) => {
    await pool.query('DELETE FROM todos WHERE id = $1 AND user_id = $2', [todoId, userId]);
};

module.exports = { getTodosByUser, createTodo, updateTodoStatus, deleteTodo };